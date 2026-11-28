import bb.cascades 1.3

// Now Playing, as scene 3 of the mockups (G:\Muzix app bb10\Ảnh ChatGPT 22_57_42 ...-3.png):
//   [v]   [logo] ONYX Music   [heart] [more]
//            rounded cover (centred)
//            title / artist (centred)
//   full-width real spectrum
//   seek bar + times
//   shuffle  prev  (( play ))  next  repeat
Page {
    id: pg
    property variant nav
    property string tabName: "player"
    property bool menuOpen: false
    property real areaH: 300
    property int coverSize: Math.max(140, Math.min(270, Math.round(pg.areaH - 84 - (player.sleepMode != 0 ? 34 : 0))))
    actionBarVisibility: ChromeVisibility.Hidden

    shortcuts: [
        Shortcut {
            key: "N"
            onTriggered: player.next()
        },
        Shortcut {
            key: "B"
            onTriggered: player.previous()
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
        layout: DockLayout {}

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill

            OxHeader {
                logo: true
                titleText: "ONYX Music"
                backIcon: "asset:///images/onyx/o_down.png"
                extraIcon: player.currentFavorite ? "asset:///images/onyx/o_heart.png" : "asset:///images/onyx/o_heart_off.png"
                extraColor: player.currentFavorite ? "#F329E8" : "#F5F2FF"
                searchIcon: "asset:///images/onyx/o_more_v.png"
                onBack: pg.nav.pop()
                onExtra: player.toggleFavorite(player.current.path)
                onSearch: pg.menuOpen = !pg.menuOpen
            }

            // cover + title take the free height
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                topPadding: 4
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                attachedObjects: [
                    LayoutUpdateHandler {
                        onLayoutFrameChanged: pg.areaH = layoutFrame.height
                    }
                ]
                ImageView {
                    horizontalAlignment: HorizontalAlignment.Center
                    imageSource: player.current.cover ? player.current.cover : "asset:///images/onyx/o_nocover.png"
                    preferredWidth: pg.coverSize
                    preferredHeight: pg.coverSize
                    scalingMethod: ScalingMethod.AspectFit
                }
                Label {
                    text: player.current.title ? player.current.title : ""
                    topMargin: 10
                    bottomMargin: 0
                    horizontalAlignment: HorizontalAlignment.Center
                    maxWidth: 660
                    textStyle.color: Color.create("#F5F2FF")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 8.5
                    textStyle.fontWeight: FontWeight.Bold
                }
                Label {
                    text: player.current.artist ? player.current.artist : ""
                    topMargin: 0
                    horizontalAlignment: HorizontalAlignment.Center
                    maxWidth: 660
                    textStyle.color: Color.create("#C9C0E0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6
                }
                // sleep timer countdown (tap = change / cancel)
                Container {
                    visible: player.sleepMode != 0
                    topMargin: 4
                    horizontalAlignment: HorizontalAlignment.Center
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    ImageView {
                        imageSource: "asset:///images/onyx/o_timer.png"
                        filterColor: Color.create("#00DDF5")
                        preferredWidth: 28
                        preferredHeight: 28
                        verticalAlignment: VerticalAlignment.Center
                    }
                    Label {
                        text: player.sleepText
                        leftMargin: 8
                        verticalAlignment: VerticalAlignment.Center
                        textStyle.color: Color.create("#00DDF5")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5.4
                    }
                    gestureHandlers: [
                        TapHandler {
                            onTapped: pg.nav.openSleep()
                        }
                    ]
                }
            }

            // real spectrum, full width
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 40
                rightPadding: 40
                topPadding: 6
                OxSpectrum {
                    maxH: 72
                    active: pg.nav ? pg.nav.top == pg : true
                }
            }

            OxSeek {
                topMargin: 10
                leftPadding: 40
                rightPadding: 40
            }

            // transport
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 30
                rightPadding: 30
                bottomPadding: 14
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 40
                    icon: "asset:///images/onyx/o_shuffle.png"
                    iconColor: player.shuffle ? "#00DDF5" : "#F5F2FF"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.toggleShuffle()
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 44
                    icon: "asset:///images/onyx/o_prev.png"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.previous()
                }
                OxButton {
                    round: true
                    preferredHeight: 96
                    iconSize: 44
                    iconColor: "#FFFFFF"
                    icon: player.playing ? "asset:///images/onyx/o_pause.png" : "asset:///images/onyx/o_play.png"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.toggle()
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 44
                    icon: "asset:///images/onyx/o_next.png"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.next()
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 40
                    icon: player.repeatMode == 2 ? "asset:///images/onyx/o_repeat1.png" : "asset:///images/onyx/o_repeat.png"
                    iconColor: player.repeatMode != 0 ? "#00DDF5" : "#F5F2FF"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.cycleRepeat()
                }
            }
        }

        // tap outside the menu closes it
        Container {
            visible: pg.menuOpen
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            preferredWidth: 720
            preferredHeight: 720
            background: Color.create("#99000000")
            gestureHandlers: [
                TapHandler {
                    onTapped: pg.menuOpen = false
                }
            ]
        }
        OxMenu {
            visible: pg.menuOpen
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Top
            items: [
                { "icon": "asset:///images/onyx/o_lyrics.png", "text": "Lời bài hát", "key": "lyrics" },
                { "icon": "asset:///images/onyx/o_plus.png", "text": "Thêm vào playlist", "key": "addpl" },
                { "icon": "asset:///images/onyx/o_queue.png", "text": "Hàng đợi", "key": "queue" },
                { "icon": "asset:///images/onyx/o_eq.png", "text": "Equalizer", "key": "eq" },
                { "icon": "asset:///images/onyx/o_timer.png", "text": "Hẹn giờ tắt", "key": "sleep" },
                { "icon": "asset:///images/onyx/o_visual.png", "text": "Visualize", "key": "visual" },
                { "icon": "asset:///images/onyx/o_search.png", "text": "Tìm kiếm", "key": "search" }
            ]
            onPicked: {
                pg.menuOpen = false;
                if (key == "queue") pg.nav.openQueue();
                else if (key == "visual") pg.nav.goTab("visual");
                else if (key == "search") pg.nav.openSearch();
                else if (key == "lyrics") pg.nav.openLyrics();
                else if (key == "eq") pg.nav.openEq();
                else if (key == "sleep") pg.nav.openSleep();
                else if (key == "addpl") pg.nav.addToPlaylist(player.current.path);
            }
        }
    }
}
