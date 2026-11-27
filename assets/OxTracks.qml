import bb.cascades 1.3

// Track list page used for: all songs, album, artist, folder, favourites.
// Album/artist/folder show a cover block; every mode has "Phát tất cả" / "Trộn bài".
Page {
    id: pg
    property variant nav
    property string tabName: "tracks"
    property string mode: "all"
    property string arg: ""
    property string titleText: ""
    property string titleImage: ""
    property string cover: ""
    property string meta: ""
    property variant tracks: []
    property int count: 0
    actionBarVisibility: ChromeVisibility.Hidden

    function load(m, a, t) {
        pg.mode = m;
        pg.arg = a;
        pg.titleText = t;
        reload();
    }
    function reload() {
        var list = [];
        if (pg.mode == "all") {
            list = library.tracks("");
            pg.titleImage = "asset:///images/onyx/h_songs.png";
        } else if (pg.mode == "favs") {
            list = library.tracksByPaths(player.favorites);
            pg.titleImage = "asset:///images/onyx/h_favs.png";
        } else if (pg.mode == "album") {
            var al = library.album(pg.arg);
            list = library.albumTracks(pg.arg);
            pg.cover = al.cover ? al.cover : "";
            pg.meta = (al.artist ? al.artist : "") + (al.meta ? "\n" + al.meta : "");
        } else if (pg.mode == "artist") {
            var ar = library.artist(pg.arg);
            list = library.artistTracks(pg.arg);
            pg.cover = ar.cover ? ar.cover : "";
            pg.meta = list.length + " bài";
        } else if (pg.mode == "folder") {
            list = library.folderTracks(pg.arg);
            pg.meta = list.length + " bài\n" + pg.arg;
        }
        pg.tracks = list;
        pg.count = list.length;
        model.clear();
        model.append(list);
    }
    onCreationCompleted: {
        library.libraryChanged.connect(pg.reload);
        player.favoritesChanged.connect(pg.reloadIfFavs);
    }
    function reloadIfFavs() {
        if (pg.mode == "favs") pg.reload();
    }

    Container {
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
            titleImage: pg.titleImage
            titleText: pg.titleText
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        // cover block (album / artist / folder)
        Container {
            visible: pg.mode == "album" || pg.mode == "artist" || pg.mode == "folder"
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 10
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            Container {
                background: Color.create("#A855F7")
                leftPadding: 3
                rightPadding: 3
                topPadding: 3
                bottomPadding: 3
                ImageView {
                    imageSource: pg.cover != "" ? pg.cover : "asset:///images/onyx/o_nocover.png"
                    preferredWidth: 120
                    preferredHeight: 120
                    scalingMethod: ScalingMethod.AspectFill
                }
            }
            Container {
                leftPadding: 14
                verticalAlignment: VerticalAlignment.Center
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                Label {
                    text: pg.mode == "folder" ? pg.titleText : pg.titleText
                    multiline: true
                    textStyle.color: Color.create("#F5F2FF")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 7
                    textStyle.fontWeight: FontWeight.Bold
                }
                Label {
                    text: pg.meta
                    multiline: true
                    textStyle.color: Color.create("#A79CC0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5
                }
            }
        }

        // play all / shuffle
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 10
            bottomPadding: 8
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            OxButton {
                small: true
                selected: true
                iconSize: 24
                icon: "asset:///images/onyx/os_play.png"
                text: "Phát tất cả"
                active: pg.count > 0
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.playTracks(pg.tracks, 0)
            }
            OxButton {
                leftMargin: 8
                small: true
                iconSize: 24
                icon: "asset:///images/onyx/os_shuffle.png"
                text: "Trộn bài"
                active: pg.count > 0
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.shuffleTracks(pg.tracks)
            }
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            layout: DockLayout {}
            Label {
                visible: pg.count == 0
                text: pg.mode == "favs" ? "Chưa có bài yêu thích. Bấm ♡ ở màn Now Playing để thêm." : "Không có bài nào"
                multiline: true
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                textStyle.textAlign: TextAlign.Center
                textStyle.color: Color.create("#A79CC0")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.5
            }
            ListView {
                property string currentPath: player.current.path ? player.current.path : ""
                property bool numbered: pg.mode == "album"
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                dataModel: ArrayDataModel {
                    id: model
                }
                listItemComponents: [
                    ListItemComponent {
                        OxRow {
                            id: tr
                            title: ListItemData.title
                            subtitle: ListItemData.artist + (tr.ListItem.view.numbered ? "" : (ListItemData.album ? " · " + ListItemData.album : ""))
                            thumb: ListItemData.thumb ? ListItemData.thumb : ""
                            rightText: ListItemData.durationText
                            current: ListItemData.path == tr.ListItem.view.currentPath
                            pressed: tr.ListItem.active
                            contextActions: [
                                ActionSet {
                                    title: ListItemData.title
                                    subtitle: ListItemData.artist
                                    ActionItem {
                                        title: "Phát tiếp theo"
                                        onTriggered: player.playNext(ListItemData)
                                    }
                                    ActionItem {
                                        title: "Thêm vào hàng đợi"
                                        onTriggered: player.enqueue(ListItemData)
                                    }
                                    ActionItem {
                                        title: player.isFavorite(ListItemData.path) ? "Bỏ yêu thích" : "Yêu thích"
                                        onTriggered: player.toggleFavorite(ListItemData.path)
                                    }
                                }
                            ]
                        }
                    }
                ]
                onTriggered: player.playTracks(pg.tracks, indexPath[0])
            }
        }

        OxMini {
            onOpenNow: pg.nav.openNowPlaying()
        }
        OxNav {
            current: "library"
            onTab: pg.nav.goTab(name)
        }
    }
}
