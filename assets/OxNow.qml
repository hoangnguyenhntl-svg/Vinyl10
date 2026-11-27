import bb.cascades 1.3

// Now Playing, laid out like the approved UI kit (G:\ONYX-UI-Kit.png):
//   [v]        Đang phát        [...]
//   [cover 256]  title / artist (violet) / album · format
//                [heart] [lyrics] [queue] [timer]
//                real spectrum
//   seek bar + times
//   shuffle  prev  (( play ))  next  repeat
//   bottom navigation
// Lyrics and sleep timer come in milestone B: shown dimmed (visible disabled state).
Page {
    id: pg
    property variant nav
    property string tabName: "player"
    property bool menuOpen: false
    actionBarVisibility: ChromeVisibility.Hidden

    // previous / next only in the player context (spec), plus the global Space/S/R/V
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
                titleText: "Đang phát"
                backIcon: "asset:///images/onyx/o_down.png"
                searchIcon: "asset:///images/onyx/o_more.png"
                onBack: pg.nav.pop()
                onSearch: pg.menuOpen = !pg.menuOpen
            }

            // cover (left) + info column (right)
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 24
                rightPadding: 20
                topPadding: 8
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                Container {
                    background: Color.create("#2E2650")
                    leftPadding: 2
                    rightPadding: 2
                    topPadding: 2
                    bottomPadding: 2
                    ImageView {
                        imageSource: player.current.cover ? player.current.cover : "asset:///images/onyx/o_nocover.png"
                        preferredWidth: 252
                        preferredHeight: 252
                        minWidth: 252
                        scalingMethod: ScalingMethod.AspectFill
                    }
                }
                Container {
                    leftPadding: 20
                    preferredHeight: 256
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                    Label {
                        text: player.current.title ? player.current.title : ""
                        bottomMargin: 0
                        textStyle.color: Color.create("#F5F2FF")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 8.5
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    Label {
                        text: player.current.artist ? player.current.artist : ""
                        topMargin: 2
                        bottomMargin: 0
                        textStyle.color: Color.create("#C084FC")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 6.2
                    }
                    Label {
                        text: (player.current.album ? "Album: " + player.current.album : "") + (player.current.format ? (player.current.album ? " · " : "") + player.current.format : "")
                        topMargin: 2
                        textStyle.color: Color.create("#A79CC0")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 4.8
                    }
                    // favourite / lyrics / queue / timer
                    Container {
                        topMargin: 4
                        layout: StackLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }
                        OxButton {
                            flat: true
                            preferredWidth: 56
                            preferredHeight: 52
                            iconSize: 36
                            icon: player.currentFavorite ? "asset:///images/onyx/o_heart.png" : "asset:///images/onyx/o_heart_off.png"
                            iconColor: player.currentFavorite ? "#F329E8" : "#A79CC0"
                            onClicked: player.toggleFavorite(player.current.path)
                        }
                        OxButton {
                            flat: true
                            active: false
                            preferredWidth: 56
                            preferredHeight: 52
                            iconSize: 34
                            icon: "asset:///images/onyx/o_lyrics.png"
                            iconColor: "#A79CC0"
                        }
                        OxButton {
                            flat: true
                            preferredWidth: 56
                            preferredHeight: 52
                            iconSize: 34
                            icon: "asset:///images/onyx/o_queue.png"
                            iconColor: "#A79CC0"
                            onClicked: pg.nav.openQueue()
                        }
                        OxButton {
                            flat: true
                            active: false
                            preferredWidth: 56
                            preferredHeight: 52
                            iconSize: 34
                            icon: "asset:///images/onyx/o_timer.png"
                            iconColor: "#A79CC0"
                        }
                    }
                    // real spectrum fills the rest of the column
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                        layout: DockLayout {}
                        OxSpectrum {
                            verticalAlignment: VerticalAlignment.Bottom
                            maxH: 84
                            active: pg.nav ? pg.nav.top == pg : true
                        }
                    }
                }
            }

            OxSeek {
                topMargin: 20
                leftPadding: 24
                rightPadding: 24
            }

            // transport
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 24
                rightPadding: 24
                topPadding: 8
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 40
                    icon: "asset:///images/onyx/o_shuffle.png"
                    iconColor: player.shuffle ? "#00DDF5" : "#A79CC0"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.toggleShuffle()
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 48
                    icon: "asset:///images/onyx/o_prev.png"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.previous()
                }
                OxButton {
                    round: true
                    preferredHeight: 96
                    iconSize: 46
                    iconColor: "#FFFFFF"
                    icon: player.playing ? "asset:///images/onyx/o_pause.png" : "asset:///images/onyx/o_play.png"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.toggle()
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 48
                    icon: "asset:///images/onyx/o_next.png"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.next()
                }
                OxButton {
                    flat: true
                    preferredHeight: 96
                    iconSize: 40
                    icon: player.repeatMode == 2 ? "asset:///images/onyx/o_repeat1.png" : "asset:///images/onyx/o_repeat.png"
                    iconColor: player.repeatMode != 0 ? "#00DDF5" : "#A79CC0"
                    layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    onClicked: player.cycleRepeat()
                }
            }

            // free space above the navigation, as in the kit
            Container {
                verticalAlignment: VerticalAlignment.Fill
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
            }

            OxNav {
                current: "player"
                onTab: pg.nav.goTab(name)
            }
        }

        // "..." menu (top right)
        Container {
            visible: pg.menuOpen
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Top
            topPadding: 62
            rightPadding: 14
            preferredWidth: 330
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create("#2E2650")
                leftPadding: 2
                rightPadding: 2
                topPadding: 2
                bottomPadding: 2
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create("#1C1633")
                    topPadding: 6
                    bottomPadding: 6
                    leftPadding: 6
                    rightPadding: 6
                    OxButton {
                        flat: true
                        center: false
                        small: true
                        iconSize: 28
                        icon: "asset:///images/onyx/o_search.png"
                        text: "Tìm kiếm"
                        onClicked: {
                            pg.menuOpen = false;
                            pg.nav.openSearch();
                        }
                    }
                    OxButton {
                        flat: true
                        center: false
                        small: true
                        iconSize: 28
                        icon: "asset:///images/onyx/o_visual.png"
                        text: "Phổ âm toàn màn hình"
                        onClicked: {
                            pg.menuOpen = false;
                            pg.nav.goTab("visual");
                        }
                    }
                    OxButton {
                        flat: true
                        center: false
                        small: true
                        iconSize: 28
                        icon: "asset:///images/onyx/o_queue.png"
                        text: "Hàng đợi"
                        onClicked: {
                            pg.menuOpen = false;
                            pg.nav.openQueue();
                        }
                    }
                }
            }
        }
    }
}
