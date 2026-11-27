import bb.cascades 1.3

// Visualize, as scene 8: big real spectrum, "< mode >" with page dots, mode thumbnails.
// Tap the spectrum for full screen. Modes available now: Spectrum Bars, Mirror Bars
// (the other modes of the spec come in milestone C).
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
            titleText: "Visualize"
            showSearch: false
            onBack: pg.nav.pop()
        }

        // spectrum area
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: 24
            rightPadding: 24
            topPadding: 10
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
                verticalAlignment: pg.modeIndex == 1 ? VerticalAlignment.Center : VerticalAlignment.Bottom
                maxH: Math.max(120, Math.round(area.layoutFrame.height) - 20)
                mirrored: pg.modeIndex == 1
                active: pg.nav ? pg.nav.top == pg : true
            }
            gestureHandlers: [
                TapHandler {
                    onTapped: pg.full = !pg.full
                }
            ]
        }

        // now playing line
        Label {
            visible: !pg.full
            text: player.hasCurrent ? (player.current.title + (player.current.artist ? " · " + player.current.artist : "")) : "Chưa phát bài nào"
            topMargin: 6
            horizontalAlignment: HorizontalAlignment.Center
            maxWidth: 660
            textStyle.color: Color.create("#A79CC0")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 5.2
        }

        // < mode >
        Container {
            visible: !pg.full
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 60
            rightPadding: 60
            topPadding: 4
            layout: DockLayout {}
            OxButton {
                flat: true
                horizontalAlignment: HorizontalAlignment.Left
                preferredWidth: 64
                preferredHeight: 56
                iconSize: 34
                icon: "asset:///images/onyx/o_left.png"
                onClicked: pg.modeIndex = (pg.modeIndex + pg.modes.length - 1) % pg.modes.length
            }
            Label {
                text: pg.modes[pg.modeIndex]
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#F5F2FF")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 7.5
                textStyle.fontWeight: FontWeight.Bold
            }
            OxButton {
                flat: true
                horizontalAlignment: HorizontalAlignment.Right
                preferredWidth: 64
                preferredHeight: 56
                iconSize: 34
                icon: "asset:///images/onyx/o_right.png"
                onClicked: pg.modeIndex = (pg.modeIndex + 1) % pg.modes.length
            }
        }
        // page dots
        Container {
            visible: !pg.full
            horizontalAlignment: HorizontalAlignment.Center
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            Container {
                preferredWidth: 12
                preferredHeight: 12
                background: Color.create(pg.modeIndex == 0 ? "#FFFFFF" : "#4B4368")
            }
            Container {
                leftMargin: 12
                preferredWidth: 12
                preferredHeight: 12
                background: Color.create(pg.modeIndex == 1 ? "#FFFFFF" : "#4B4368")
            }
        }

        // mode thumbnails
        Container {
            visible: !pg.full
            horizontalAlignment: HorizontalAlignment.Center
            topPadding: 14
            bottomPadding: 18
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            Container {
                preferredWidth: 124
                preferredHeight: 124
                layout: DockLayout {}
                ImageView {
                    imageSource: pg.modeIndex == 0 ? "asset:///images/onyx/card_press.amd" : "asset:///images/onyx/card.amd"
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                }
                ImageView {
                    imageSource: "asset:///images/onyx/viz_bars.png"
                    preferredWidth: 112
                    preferredHeight: 112
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                }
                gestureHandlers: [
                    TapHandler {
                        onTapped: pg.modeIndex = 0
                    }
                ]
            }
            Container {
                leftMargin: 20
                preferredWidth: 124
                preferredHeight: 124
                layout: DockLayout {}
                ImageView {
                    imageSource: pg.modeIndex == 1 ? "asset:///images/onyx/card_press.amd" : "asset:///images/onyx/card.amd"
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                }
                ImageView {
                    imageSource: "asset:///images/onyx/viz_mirror.png"
                    preferredWidth: 112
                    preferredHeight: 112
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                }
                gestureHandlers: [
                    TapHandler {
                        onTapped: pg.modeIndex = 1
                    }
                ]
            }
        }
    }
}
