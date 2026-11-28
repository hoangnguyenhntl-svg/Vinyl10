import bb.cascades 1.3

// Visualize, as scene 8: ChatGPT neon backdrop (viz_bg, horizon at y=300), the real spectrum
// standing on the horizon with a faint reflection, "< mode >" + dots, mode thumbnails.
// Modes: Spectrum Bars, Mirror Bars, Circle, Particles. Tap the visual to hide the controls.
Page {
    id: pg
    property variant nav
    property string tabName: "visual"
    property int modeIndex: 0
    property variant modes: ["Spectrum Bars", "Mirror Bars", "Circle", "Particles"]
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
            verticalAlignment: pg.full ? VerticalAlignment.Center : VerticalAlignment.Fill

            OxHeader {
                visible: !pg.full
                titleText: "Visualize"
                showSearch: false
                onBack: pg.nav.pop()
            }

            // visual area: 720 x 390, backdrop horizon at y = 300
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                preferredHeight: 390
                layout: DockLayout {}
                ImageView {
                    imageSource: "asset:///images/onyx/viz_bg.png"
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    scalingMethod: ScalingMethod.Fill
                }
                // bars standing on the horizon
                Container {
                    visible: pg.modeIndex == 0
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Top
                    leftPadding: 30
                    rightPadding: 30
                    topPadding: 40
                    OxSpectrum {
                        id: mainBars
                        maxH: 258
                        gap: 8
                        active: pg.modeIndex == 0 && (pg.nav ? pg.nav.top == pg : true)
                    }
                }
                // reflection below the horizon (same real data, flipped, faint)
                Container {
                    visible: pg.modeIndex == 0
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Top
                    leftPadding: 30
                    rightPadding: 30
                    topPadding: 302
                    opacity: 0.22
                    OxSpectrum {
                        maxH: 258
                        gap: 8
                        scaleY: -0.3
                        showNote: false
                        pivotY: -129
                        // mirrors the main bars' levels instead of analysing a second time
                        active: false
                        levels: mainBars.levels
                    }
                }
                // mirrored bars centred in the upper part
                Container {
                    visible: pg.modeIndex == 1
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Top
                    leftPadding: 30
                    rightPadding: 30
                    topPadding: 30
                    OxSpectrum {
                        maxH: 270
                        gap: 7
                        mirrored: true
                        active: pg.modeIndex == 1 && (pg.nav ? pg.nav.top == pg : true)
                    }
                }
                // particles: glowing dots rising with each band
                Container {
                    visible: pg.modeIndex == 3
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Top
                    leftPadding: 24
                    rightPadding: 24
                    topPadding: 6
                    OxSpectrum {
                        maxH: 300
                        particles: true
                        active: pg.modeIndex == 3 && (pg.nav ? pg.nav.top == pg : true)
                    }
                }
                // circle
                Container {
                    visible: pg.modeIndex == 2
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Top
                    topPadding: 14
                    OxSpectrum {
                        maxH: 340
                        circle: true
                        active: pg.modeIndex == 2 && (pg.nav ? pg.nav.top == pg : true)
                    }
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
                topMargin: 2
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
                layout: DockLayout {}
                OxButton {
                    flat: true
                    horizontalAlignment: HorizontalAlignment.Left
                    preferredWidth: 64
                    preferredHeight: 50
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
                    preferredHeight: 50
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
                    preferredWidth: 10
                    preferredHeight: 10
                    background: Color.create(pg.modeIndex == 0 ? "#FFFFFF" : "#4B4368")
                }
                Container {
                    leftMargin: 12
                    preferredWidth: 10
                    preferredHeight: 10
                    background: Color.create(pg.modeIndex == 1 ? "#FFFFFF" : "#4B4368")
                }
                Container {
                    leftMargin: 12
                    preferredWidth: 10
                    preferredHeight: 10
                    background: Color.create(pg.modeIndex == 2 ? "#FFFFFF" : "#4B4368")
                }
                Container {
                    leftMargin: 12
                    preferredWidth: 10
                    preferredHeight: 10
                    background: Color.create(pg.modeIndex == 3 ? "#FFFFFF" : "#4B4368")
                }
            }

            // mode thumbnails (ChatGPT art)
            Container {
                visible: !pg.full
                horizontalAlignment: HorizontalAlignment.Center
                topPadding: 10
                bottomPadding: 8
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                OxVizThumb {
                    image: "asset:///images/onyx/viz_t0.png"
                    selected: pg.modeIndex == 0
                    onClicked: pg.modeIndex = 0
                }
                OxVizThumb {
                    leftMargin: 18
                    image: "asset:///images/onyx/viz_t1.png"
                    selected: pg.modeIndex == 1
                    onClicked: pg.modeIndex = 1
                }
                OxVizThumb {
                    leftMargin: 18
                    image: "asset:///images/onyx/viz_t2.png"
                    selected: pg.modeIndex == 2
                    onClicked: pg.modeIndex = 2
                }
                OxVizThumb {
                    leftMargin: 18
                    image: "asset:///images/onyx/viz_t3.png"
                    selected: pg.modeIndex == 3
                    onClicked: pg.modeIndex = 3
                }
            }
        }
    }
}
