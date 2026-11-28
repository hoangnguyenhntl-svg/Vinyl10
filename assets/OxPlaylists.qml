import bb.cascades 1.3
import bb.system 1.2

// Playlists, as scene 6: "Nhạc yêu thích" first (favourites), then the user's playlists.
// [+] creates a playlist; ⋮ (or long press) = play / rename / delete.
// Tracks are added from a song's long-press menu ("Thêm vào playlist").
Page {
    id: pg
    property variant nav
    property string tabName: "playlists"
    property string menuName: ""
    actionBarVisibility: ChromeVisibility.Hidden

    function reload() {
        var rows = [];
        var favs = player.favorites;
        rows.push({ "name": "", "title": "Nhạc yêu thích", "count": favs.length, "thumb": "", "fav": true });
        var all = playlists.all;
        for (var i = 0; i < all.length; ++i) {
            var p = all[i];
            var th = "";
            if (p.first != "") {
                var t = library.tracksByPaths([p.first]);
                if (t.length > 0 && t[0].thumb) th = t[0].thumb;
            }
            rows.push({ "name": p.name, "title": p.name, "count": p.count, "thumb": th, "fav": false });
        }
        model.clear();
        model.append(rows);
    }
    function openMenu(name) {
        pg.menuName = name;
        actions.clearList();
        actions.appendItem("Phát");
        actions.appendItem("Trộn bài");
        if (name != "") {
            actions.appendItem("Đổi tên");
            actions.appendItem("Xoá playlist");
        }
        actions.title = name == "" ? "Nhạc yêu thích" : name;
        actions.show();
    }
    function tracksOf(name) {
        return library.tracksByPaths(name == "" ? player.favorites : playlists.paths(name));
    }
    onCreationCompleted: {
        playlists.changed.connect(pg.reload);
        player.favoritesChanged.connect(pg.reload);
        library.libraryChanged.connect(pg.reload);
        pg.reload();
    }

    attachedObjects: [
        SystemPrompt {
            id: createPrompt
            title: "Playlist mới"
            body: "Nhập tên playlist"
            inputField.emptyText: "Ví dụ: Chill buổi tối"
            confirmButton.label: "Tạo"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value == SystemUiResult.ConfirmButtonSelection) {
                    var n = createPrompt.inputFieldTextEntry();
                    if (!playlists.create(n)) toast.body = "Tên trống hoặc đã có playlist này";
                    else toast.body = "Đã tạo \"" + n + "\". Giữ lâu một bài hát → Thêm vào playlist.";
                    toast.show();
                }
            }
        },
        SystemPrompt {
            id: renamePrompt
            title: "Đổi tên playlist"
            confirmButton.label: "Lưu"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value == SystemUiResult.ConfirmButtonSelection) {
                    if (!playlists.rename(pg.menuName, renamePrompt.inputFieldTextEntry())) {
                        toast.body = "Tên trống hoặc đã có playlist này";
                        toast.show();
                    }
                }
            }
        },
        SystemDialog {
            id: deleteDialog
            title: "Xoá playlist?"
            confirmButton.label: "Xoá"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value == SystemUiResult.ConfirmButtonSelection) playlists.remove(pg.menuName);
            }
        },
        SystemListDialog {
            id: actions
            confirmButton.label: "Chọn"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value != SystemUiResult.ConfirmButtonSelection) return;
                var sel = actions.selectedIndices;
                if (sel.length == 0) return;
                var i = sel[0];
                var list = pg.tracksOf(pg.menuName);
                if (i == 0) {
                    if (list.length > 0) player.playTracks(list, 0);
                } else if (i == 1) {
                    if (list.length > 0) player.shuffleTracks(list);
                } else if (i == 2) {
                    renamePrompt.inputField.defaultText = pg.menuName;
                    renamePrompt.show();
                } else if (i == 3) {
                    deleteDialog.body = "\"" + pg.menuName + "\" sẽ bị xoá (các bài hát vẫn còn trong máy).";
                    deleteDialog.show();
                }
            }
        },
        SystemToast {
            id: toast
        }
    ]

    Container {
        OxFocusSink {}
        background: pageBg.imagePaint
        attachedObjects: [
            ImagePaintDefinition {
                id: pageBg
                imageSource: "asset:///images/onyx/bg.png"
            }
        ]
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill

        OxHeader {
            logo: true
            titleText: "Playlist"
            searchIcon: "asset:///images/onyx/o_plus.png"
            onBack: pg.nav.pop()
            onSearch: createPrompt.show()
        }

        ListView {
            id: list
            property variant page: pg
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            topPadding: 6
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            dataModel: ArrayDataModel {
                id: model
            }
            listItemComponents: [
                ListItemComponent {
                    Container {
                        id: it
                        horizontalAlignment: HorizontalAlignment.Fill
                        leftPadding: 20
                        rightPadding: 20
                        bottomPadding: 10
                        Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredHeight: 104
                            layout: DockLayout {}
                            OxCard {
                                color: "#1C1633"
                                borderColor: it.ListItem.active ? "#00DDF5" : "#3A2D66"
                                radius: 18
                            }
                            Container {
                                horizontalAlignment: HorizontalAlignment.Fill
                                verticalAlignment: VerticalAlignment.Fill
                                leftPadding: 12
                                rightPadding: 6
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                // cover: pink heart tile for favourites, first track cover otherwise
                                Container {
                                    verticalAlignment: VerticalAlignment.Center
                                    preferredWidth: 84
                                    preferredHeight: 84
                                    minWidth: 84
                                    layout: DockLayout {}
                                    OxCard {
                                        visible: ListItemData.fav || ListItemData.thumb == ""
                                        color: ListItemData.fav ? "#C026D3" : "#2A2245"
                                        radius: 14
                                    }
                                    ImageView {
                                        visible: ListItemData.fav || ListItemData.thumb == ""
                                        imageSource: ListItemData.fav ? "asset:///images/onyx/o_heart.png" : "asset:///images/onyx/o_playlist.png"
                                        filterColor: Color.create(ListItemData.fav ? "#FFD1F5" : "#C084FC")
                                        preferredWidth: 44
                                        preferredHeight: 44
                                        horizontalAlignment: HorizontalAlignment.Center
                                        verticalAlignment: VerticalAlignment.Center
                                    }
                                    ImageView {
                                        visible: !ListItemData.fav && ListItemData.thumb != ""
                                        imageSource: ListItemData.thumb
                                        preferredWidth: 84
                                        preferredHeight: 84
                                        scalingMethod: ScalingMethod.AspectFit
                                    }
                                }
                                Container {
                                    leftPadding: 20
                                    verticalAlignment: VerticalAlignment.Center
                                    layoutProperties: StackLayoutProperties {
                                        spaceQuota: 1
                                    }
                                    Label {
                                        text: ListItemData.title
                                        bottomMargin: 0
                                        textStyle.color: Color.create("#F5F2FF")
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 7.5
                                        textStyle.fontWeight: FontWeight.Bold
                                    }
                                    Label {
                                        text: ListItemData.count + " bài hát"
                                        topMargin: 0
                                        textStyle.color: Color.create("#C9C0E0")
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 6
                                    }
                                }
                                Container {
                                    verticalAlignment: VerticalAlignment.Center
                                    preferredWidth: 64
                                    preferredHeight: 84
                                    layout: DockLayout {}
                                    ImageView {
                                        imageSource: "asset:///images/onyx/o_more_v.png"
                                        filterColor: Color.create("#F5F2FF")
                                        preferredWidth: 36
                                        preferredHeight: 36
                                        horizontalAlignment: HorizontalAlignment.Center
                                        verticalAlignment: VerticalAlignment.Center
                                    }
                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                event.consume();
                                                it.ListItem.view.page.openMenu(ListItemData.name);
                                            }
                                        }
                                    ]
                                }
                            }
                        }
                    }
                }
            ]
            onTriggered: {
                var d = model.data(indexPath);
                pg.nav.openPlaylist(d.name);
            }
        }

        OxMini {
            bottomPadding: 8
            onOpenNow: pg.nav.openNowPlaying()
        }
    }
}
