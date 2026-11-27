import bb.cascades 1.3

// ONYX Music - navigation root + Home screen.
NavigationPane {
    id: nav
    peekEnabled: false
    backButtonsVisible: false

    // ---------- navigation helpers (pages get .nav = this pane) ----------
    function pushPage(def) {
        var p = def.createObject();
        p.nav = nav;
        nav.push(p);
        return p;
    }
    function goTab(name) {
        if (name == "home") {
            if (nav.top != home) nav.navigateTo(home);
            return;
        }
        if (nav.top && nav.top.tabName == name) return;
        if (name == "player" && !player.hasCurrent) return;
        if (nav.top != home) nav.navigateTo(home);
        if (name == "library") pushPage(libraryDef);
        else if (name == "player") pushPage(nowDef);
        else if (name == "visual") pushPage(visualDef);
        else if (name == "settings") pushPage(settingsDef);
    }
    function openNowPlaying() {
        if (!player.hasCurrent) return;
        if (nav.top && nav.top.tabName == "player") return;
        pushPage(nowDef);
    }
    function openSearch() {
        if (nav.top && nav.top.tabName == "search") return;
        pushPage(searchDef);
    }
    function openTracks(mode, arg, title) {
        var p = pushPage(tracksDef);
        p.load(mode, arg, title);
    }
    function openGroups(mode) {
        var p = pushPage(groupsDef);
        p.load(mode);
    }
    function openAlbums() {
        pushPage(albumsDef);
    }
    function openQueue() {
        if (nav.top && nav.top.tabName == "queue") return;
        pushPage(queueDef);
    }

    onPopTransitionEnded: page.destroy()
    onNavigateToTransitionEnded: {
        for (var i = 0; i < pages.length; ++i) pages[i].destroy();
    }

    // global keyboard shortcuts (spec): Space play/pause, S shuffle, R repeat, V visualizer
    shortcuts: [
        Shortcut {
            key: "Space"
            onTriggered: player.toggle()
        },
        Shortcut {
            key: "S"
            onTriggered: player.toggleShuffle()
        },
        Shortcut {
            key: "R"
            onTriggered: player.cycleRepeat()
        },
        Shortcut {
            key: "V"
            onTriggered: nav.goTab("visual")
        }
    ]

    attachedObjects: [
        ComponentDefinition {
            id: libraryDef
            source: "OxLibrary.qml"
        },
        ComponentDefinition {
            id: tracksDef
            source: "OxTracks.qml"
        },
        ComponentDefinition {
            id: albumsDef
            source: "OxAlbums.qml"
        },
        ComponentDefinition {
            id: groupsDef
            source: "OxGroups.qml"
        },
        ComponentDefinition {
            id: searchDef
            source: "OxSearch.qml"
        },
        ComponentDefinition {
            id: nowDef
            source: "OxNow.qml"
        },
        ComponentDefinition {
            id: visualDef
            source: "OxVisual.qml"
        },
        ComponentDefinition {
            id: queueDef
            source: "OxQueue.qml"
        },
        ComponentDefinition {
            id: settingsDef
            source: "OxSettings.qml"
        }
    ]

    // ======================= HOME =======================
    Page {
        id: home
        property string tabName: "home"
        property int recentCount: 0
        actionBarVisibility: ChromeVisibility.Hidden

        function greeting() {
            var h = new Date().getHours();
            return h < 11 ? "Chào buổi sáng" : (h < 14 ? "Chào buổi trưa" : (h < 18 ? "Chào buổi chiều" : "Chào buổi tối"));
        }
        function reloadRecent() {
            recentModel.clear();
            recentModel.append(library.tracksByPaths(player.recent));
            home.recentCount = recentModel.size();
        }
        onCreationCompleted: {
            library.libraryChanged.connect(home.reloadRecent);
            player.recentChanged.connect(home.reloadRecent);
            home.reloadRecent();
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
                titleImage: "asset:///images/onyx/h_home.png"
                showBack: false
                onSearch: nav.openSearch()
            }

            // waveform banner: live spectrum while playing, ONYX logo otherwise
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 16
                rightPadding: 16
                topPadding: 10
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    preferredHeight: 120
                    layout: DockLayout {}
                    ImageView {
                        imageSource: "asset:///images/onyx/banner.png"
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        scalingMethod: ScalingMethod.AspectFill
                        opacity: player.playing && player.spectrumReady ? 0.35 : 1.0
                    }
                    OxSpectrum {
                        verticalAlignment: VerticalAlignment.Bottom
                        maxH: 100
                        active: nav.top == home
                    }
                    Container {
                        leftPadding: 22
                        topPadding: 12
                        Label {
                            text: home.greeting()
                            bottomMargin: 0
                            textStyle.color: Color.create("#FFFFFF")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 9
                            textStyle.fontWeight: FontWeight.Bold
                        }
                        Label {
                            text: library.trackCount + " bài hát · " + library.albumCount + " album"
                            topMargin: 0
                            textStyle.color: Color.create("#E6DFFF")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 5.5
                        }
                    }
                }
            }

            // empty library
            Container {
                visible: library.trackCount == 0
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 16
                rightPadding: 16
                topPadding: 16
                Label {
                    text: library.scanning ? "Đang quét nhạc…" : "Chưa có nhạc. Chép MP3 / FLAC / M4A vào thư mục Music trên máy hoặc thẻ nhớ rồi bấm Quét nhạc."
                    multiline: true
                    textStyle.color: Color.create("#A79CC0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6
                }
                OxButton {
                    topMargin: 10
                    icon: "asset:///images/onyx/os_refresh.png"
                    text: library.scanning ? "Đang quét…" : "Quét nhạc"
                    active: !library.scanning
                    onClicked: library.rescan()
                }
            }

            // four shortcuts
            Container {
                visible: library.trackCount > 0
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 16
                rightPadding: 16
                topPadding: 10
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxButton {
                        center: false
                        iconColor: "#C084FC"
                        icon: "asset:///images/onyx/o_song.png"
                        iconSize: 30
                        text: "Bài hát"
                        note: "" + library.trackCount
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openTracks("all", "", "")
                    }
                    OxButton {
                        leftMargin: 8
                        center: false
                        iconColor: "#C084FC"
                        icon: "asset:///images/onyx/o_album.png"
                        iconSize: 30
                        text: "Album"
                        note: "" + library.albumCount
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openAlbums()
                    }
                }
                Container {
                    topMargin: 8
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxButton {
                        center: false
                        iconColor: "#C084FC"
                        icon: "asset:///images/onyx/o_artist.png"
                        iconSize: 30
                        text: "Nghệ sĩ"
                        note: "" + library.artistCount
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openGroups("artist")
                    }
                    OxButton {
                        leftMargin: 8
                        center: false
                        iconColor: "#C084FC"
                        icon: "asset:///images/onyx/o_heart.png"
                        iconSize: 30
                        text: "Yêu thích"
                        note: "" + player.favorites.length
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openTracks("favs", "", "")
                    }
                }
            }

            // recently played
            Container {
                visible: library.trackCount > 0
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 16
                topPadding: 12
                bottomPadding: 8
                Label {
                    text: "Nghe gần đây"
                    textStyle.color: Color.create("#F5F2FF")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 7
                    textStyle.fontWeight: FontWeight.Bold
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
                    visible: library.trackCount > 0 && home.recentCount == 0
                    text: "Chưa nghe bài nào"
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Top
                    textStyle.color: Color.create("#A79CC0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5.5
                }
                ListView {
                    id: recentList
                    property string currentPath: player.current.path ? player.current.path : ""
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    scrollIndicatorMode: ScrollIndicatorMode.None
                    dataModel: ArrayDataModel {
                        id: recentModel
                    }
                    listItemComponents: [
                        ListItemComponent {
                            OxRow {
                                id: rr
                                title: ListItemData.title
                                subtitle: ListItemData.artist
                                thumb: ListItemData.thumb ? ListItemData.thumb : ""
                                current: ListItemData.path == rr.ListItem.view.currentPath
                                pressed: rr.ListItem.active
                            }
                        }
                    ]
                    onTriggered: {
                        var list = [];
                        for (var i = 0; i < recentModel.size(); ++i) list.push(recentModel.value(i));
                        player.playTracks(list, indexPath[0]);
                    }
                }
            }

            OxMini {
                onOpenNow: nav.openNowPlaying()
            }
            OxNav {
                current: "home"
                onTab: nav.goTab(name)
            }
        }
    }
}
