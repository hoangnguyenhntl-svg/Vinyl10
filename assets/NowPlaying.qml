import bb.cascades 1.2

// Now playing, laid out like a virtual-pet screen:
// clock header / heart stats / pixel room (album cover in the wall frame) / visualizer /
// "ĐANG NGHE" bar / six control tiles.
Page {
    id: np
    property variant navPane
    actionBarVisibility: ChromeVisibility.Hidden

    // room.png is 720 x 349; the empty picture frame inside it is at (133,132) 65 x 67
    property real boxW: 720
    property real boxH: 349
    property real s: Math.max(0.3, Math.min(np.boxW / 720, np.boxH / 349))
    property int qlen: player.queue.length

    function two(n) {
        return n < 10 ? "0" + n : "" + n;
    }

    shortcuts: [
        Shortcut {
            key: "P"
            onTriggered: player.toggle()
        },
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
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: gridPaint.imagePaint
        attachedObjects: [
            ImagePaintDefinition {
                id: gridPaint
                imageSource: "asset:///images/px/grid.png"
                repeatPattern: RepeatPattern.XY
            }
        ]

        PxHeader {
            showBack: true
            onBack: np.navPane.pop()
        }

        // ---- stats: hearts | sparkles | battery, track no., library size ----
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            topPadding: 6
            leftPadding: 20
            rightPadding: 20
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            Container {
                verticalAlignment: VerticalAlignment.Center
                PxHearts {
                    label: "asset:///images/px/lbl2_prog.png"
                    value: Math.min(5, Math.ceil(player.progress * 5))
                }
                PxHearts {
                    topMargin: 2
                    label: "asset:///images/px/lbl2_queue.png"
                    value: np.qlen > 0 ? Math.min(5, Math.ceil((player.queueIndex + 1) * 5 / np.qlen)) : 0
                }
                PxHearts {
                    topMargin: 2
                    label: "asset:///images/px/lbl2_love.png"
                    value: player.currentFavorite ? 5 : 0
                }
            }
            Container {
                verticalAlignment: VerticalAlignment.Fill
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                layout: DockLayout {}
                ImageView {
                    imageSource: "asset:///images/px/g_spark_pink.png"
                    preferredWidth: 30
                    preferredHeight: 30
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Top
                    translationX: -16
                    translationY: 2
                }
                ImageView {
                    imageSource: "asset:///images/px/g_spark_lav.png"
                    preferredWidth: 34
                    preferredHeight: 34
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                    translationX: 22
                }
                ImageView {
                    imageSource: "asset:///images/px/g_spark_mint.png"
                    preferredWidth: 26
                    preferredHeight: 26
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Bottom
                    translationX: -8
                    translationY: -2
                }
            }
            Container {
                verticalAlignment: VerticalAlignment.Center
                ImageView {
                    imageSource: player.playing ? "asset:///images/px/battery_s3.png" : "asset:///images/px/battery_s1.png"
                    horizontalAlignment: HorizontalAlignment.Right
                }
                Container {
                    topMargin: 2
                    horizontalAlignment: HorizontalAlignment.Right
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    ImageView {
                        imageSource: "asset:///images/px/lbl2_track.png"
                        verticalAlignment: VerticalAlignment.Center
                    }
                    PxNumber {
                        leftMargin: 8
                        prefix: "n"
                        verticalAlignment: VerticalAlignment.Center
                        text: np.two(player.queueIndex + 1)
                    }
                }
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    preferredHeight: 3
                    topMargin: 0
                    bottomMargin: 0
                    background: Color.create("#F29BB5")
                }
                Container {
                    horizontalAlignment: HorizontalAlignment.Right
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    ImageView {
                        imageSource: "asset:///images/px/lbl2_lib.png"
                        verticalAlignment: VerticalAlignment.Center
                    }
                    PxNumber {
                        leftMargin: 8
                        prefix: "n"
                        verticalAlignment: VerticalAlignment.Center
                        text: "" + library.trackCount
                    }
                }
            }
        }

        // ---- the room (scales to the space left) ----
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            topMargin: 4
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            layout: DockLayout {}
            attachedObjects: [
                LayoutUpdateHandler {
                    onLayoutFrameChanged: {
                        np.boxW = Math.max(1, layoutFrame.width);
                        np.boxH = Math.max(1, layoutFrame.height);
                    }
                }
            ]

            Container {
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Bottom
                preferredWidth: Math.round(720 * np.s)
                preferredHeight: Math.round(349 * np.s)
                layout: AbsoluteLayout {}

                ImageView {
                    imageSource: "asset:///images/px/room.png"
                    preferredWidth: Math.round(720 * np.s)
                    preferredHeight: Math.round(349 * np.s)
                    scalingMethod: ScalingMethod.Fill
                }
                // album cover inside the wall frame
                ImageView {
                    layoutProperties: AbsoluteLayoutProperties {
                        positionX: Math.round(133 * np.s)
                        positionY: Math.round(132 * np.s)
                    }
                    imageSource: player.current.cover ? player.current.cover : "asset:///images/px/nocover.png"
                    preferredWidth: Math.round(65 * np.s)
                    preferredHeight: Math.round(67 * np.s)
                    scalingMethod: ScalingMethod.AspectFill
                }
            }
        }

        // ---- visualizer (also the seek bar) ----
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            topPadding: 6
            leftPadding: 22
            rightPadding: 22
            PxVisualizer {
            }
        }

        // ---- ĐANG NGHE: title    1:23/4:56 ----
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            topPadding: 6
            leftPadding: 14
            rightPadding: 14
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                preferredHeight: 52
                layout: DockLayout {}
                ImageView {
                    imageSource: "asset:///images/px/pill.amd"
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                }
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Center
                    leftPadding: 20
                    rightPadding: 18
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    ImageView {
                        imageSource: "asset:///images/px/lbl2_now.png"
                        verticalAlignment: VerticalAlignment.Center
                    }
                    Label {
                        text: (player.current.title ? player.current.title : "") + (player.current.artist ? " - " + player.current.artist : "")
                        leftMargin: 10
                        verticalAlignment: VerticalAlignment.Center
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                        textStyle.color: Color.create("#3B2E52")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 6
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    Label {
                        text: player.positionText + "/" + player.durationText
                        leftMargin: 8
                        verticalAlignment: VerticalAlignment.Center
                        textStyle.color: Color.create("#7A6C93")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    ImageView {
                        imageSource: "asset:///images/px/heart_s.png"
                        leftMargin: 8
                        verticalAlignment: VerticalAlignment.Center
                    }
                }
            }
        }

        // ---- control tiles ----
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            topMargin: 6
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                preferredHeight: 3
                background: Color.create("#5E4E74")
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create("#CDB9E0")
                topPadding: 8
                bottomPadding: 8
                leftPadding: 10
                rightPadding: 10
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                PxTile {
                    icon: "asset:///images/px/g_shuffle.png"
                    label: "asset:///images/px/t_shuffle.png"
                    selected: player.shuffle
                    onClicked: player.toggleShuffle()
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
                PxTile {
                    icon: "asset:///images/px/g_prev.png"
                    label: "asset:///images/px/t_prev.png"
                    onClicked: player.previous()
                    leftMargin: 6
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
                PxTile {
                    icon: player.playing ? "asset:///images/px/g_pause.png" : "asset:///images/px/g_play.png"
                    label: player.playing ? "asset:///images/px/t_pause.png" : "asset:///images/px/t_play.png"
                    selected: true
                    onClicked: player.toggle()
                    leftMargin: 6
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
                PxTile {
                    icon: "asset:///images/px/g_next.png"
                    label: "asset:///images/px/t_next.png"
                    onClicked: player.next()
                    leftMargin: 6
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
                PxTile {
                    icon: "asset:///images/px/g_repeat.png"
                    label: player.repeatMode == 2 ? "asset:///images/px/t_repeat1.png" : "asset:///images/px/t_repeat.png"
                    selected: player.repeatMode != 0
                    onClicked: player.cycleRepeat()
                    leftMargin: 6
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
                PxTile {
                    icon: player.currentFavorite ? "asset:///images/px/g_heart_on.png" : "asset:///images/px/g_heart_off.png"
                    label: "asset:///images/px/t_like.png"
                    selected: player.currentFavorite
                    onClicked: player.toggleFavorite(player.current.path)
                    leftMargin: 6
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
            }
        }
    }
}
