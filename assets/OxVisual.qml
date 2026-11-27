import bb.cascades 1.3

// Visualizer: large real spectrum, mode selector, tap the spectrum for full screen.
// Milestone A modes: Spectrum Bars, Mirror Bars (the other four come in milestone C).
Page {
    id: pg
    property variant nav
    property string tabName: "visual"
    property int modeIndex: 0
    property variant modes: ["Spectrum Bars", "Mirror Bars"]
    property bool full: false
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
            visible: !pg.full
            titleImage: "asset:///images/onyx/h_visual.png"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }
        Label {
            visible: !pg.full
            text: player.hasCurrent ? (player.current.title + (player.current.artist ? " · " + player.current.artist : "")) : "Chưa phát bài nào"
            horizontalAlignment: HorizontalAlignment.Center
            maxWidth: 680
            textStyle.color: Color.create("#A79CC0")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 5.2
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 8
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            layout: DockLayout {}
            attachedObjects: [
                LayoutUpdateHandler {
                    id: area
                }
            ]
            OxSpectrum {
                verticalAlignment: VerticalAlignment.Bottom
                maxH: Math.max(120, Math.round(area.layoutFrame.height) - 12)
                mirrored: pg.modeIndex == 1
                active: pg.nav ? pg.nav.top == pg : true
            }
            gestureHandlers: [
                TapHandler {
                    onTapped: pg.full = !pg.full
                }
            ]
        }

        // mode selector
        Container {
            visible: !pg.full
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 6
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            OxButton {
                small: true
                preferredWidth: 90
                iconSize: 24
                icon: "asset:///images/onyx/os_left.png"
                onClicked: pg.modeIndex = (pg.modeIndex + pg.modes.length - 1) % pg.modes.length
            }
            OxButton {
                leftMargin: 6
                small: true
                text: pg.modes[pg.modeIndex]
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            OxButton {
                leftMargin: 6
                small: true
                preferredWidth: 90
                iconSize: 24
                icon: "asset:///images/onyx/os_right.png"
                onClicked: pg.modeIndex = (pg.modeIndex + 1) % pg.modes.length
            }
        }

        OxSeek {
            visible: !pg.full
            topMargin: 4
        }

        Container {
            visible: !pg.full
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 2
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            OxButton {
                small: true
                iconSize: 26
                flat: true
                icon: "asset:///images/onyx/os_shuffle.png"
                iconColor: player.shuffle ? "#00DDF5" : "#F5F2FF"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.toggleShuffle()
            }
            OxButton {
                leftMargin: 6
                small: true
                iconSize: 26
                flat: true
                icon: "asset:///images/onyx/os_prev.png"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.previous()
            }
            OxButton {
                leftMargin: 6
                round: true
                iconSize: 26
                iconColor: "#FFFFFF"
                icon: player.playing ? "asset:///images/onyx/os_pause.png" : "asset:///images/onyx/os_play.png"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.toggle()
            }
            OxButton {
                leftMargin: 6
                small: true
                iconSize: 26
                flat: true
                icon: "asset:///images/onyx/os_next.png"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.next()
            }
            OxButton {
                leftMargin: 6
                small: true
                iconSize: 26
                flat: true
                icon: player.repeatMode == 2 ? "asset:///images/onyx/os_repeat1.png" : "asset:///images/onyx/os_repeat.png"
                iconColor: player.repeatMode != 0 ? "#00DDF5" : "#F5F2FF"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.cycleRepeat()
            }
        }

        OxNav {
            visible: !pg.full
            current: "visual"
            onTab: pg.nav.goTab(name)
        }
    }
}
