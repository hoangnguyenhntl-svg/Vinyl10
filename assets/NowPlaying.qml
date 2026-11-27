import bb.cascades 1.2

Page {
    id: np
    property variant navPane
    actionBarVisibility: ChromeVisibility.Hidden

    function syncSpin() {
        if (player.playing) spin.play();
        else spin.stop();
    }
    property bool isPlaying: player.playing
    onIsPlayingChanged: np.syncSpin()
    onCreationCompleted: np.syncSpin()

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
        layout: DockLayout {}
        background: Color.create("#1a1214")

        ImageView {
            imageSource: player.current.bg ? player.current.bg : "asset:///images/bg_default.jpg"
            scalingMethod: ScalingMethod.AspectFill
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: Color.create("#1f000000")
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            topPadding: 14
            leftPadding: 24
            rightPadding: 24

            // top bar
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                IconButton {
                    icon: "asset:///images/ic_back.png"
                    bgImage: "asset:///images/circle_glass.png"
                    size: 64
                    iconSize: 34
                    onClicked: np.navPane.pop()
                }
                Label {
                    text: "ĐANG PHÁT"
                    verticalAlignment: VerticalAlignment.Center
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                    textStyle.textAlign: TextAlign.Center
                    textStyle.color: Color.create("#b3ffffff")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5
                    textStyle.fontWeight: FontWeight.Bold
                }
                IconButton {
                    icon: player.currentFavorite ? "asset:///images/ic_heart_fill.png" : "asset:///images/ic_heart.png"
                    bgImage: "asset:///images/circle_glass.png"
                    size: 64
                    iconSize: 32
                    onClicked: player.toggleFavorite(player.current.path)
                }
            }

            // cover + spinning vinyl
            Container {
                horizontalAlignment: HorizontalAlignment.Center
                topPadding: 8
                preferredWidth: 410
                preferredHeight: 288
                layout: DockLayout {}
                ImageView {
                    id: disc
                    imageSource: "asset:///images/vinyl.png"
                    preferredWidth: 262
                    preferredHeight: 262
                    translationX: 140
                    verticalAlignment: VerticalAlignment.Center
                    animations: [
                        RotateTransition {
                            id: spin
                            fromAngleZ: 0
                            toAngleZ: 360
                            duration: 7000
                            repeatCount: AnimationRepeatCount.Forever
                            easingCurve: StockCurve.Linear
                        }
                    ]
                }
                ImageView {
                    imageSource: "asset:///images/shadow.amd"
                    preferredWidth: 330
                    preferredHeight: 330
                    translationX: -23
                    translationY: -6
                    verticalAlignment: VerticalAlignment.Center
                }
                ImageView {
                    imageSource: player.current.cover ? player.current.cover : "asset:///images/nocover.png"
                    preferredWidth: 280
                    preferredHeight: 280
                    verticalAlignment: VerticalAlignment.Center
                }
            }

            // title / artist
            Label {
                text: player.current.title ? player.current.title : ""
                horizontalAlignment: HorizontalAlignment.Fill
                topMargin: 14
                bottomMargin: 0
                textStyle.textAlign: TextAlign.Center
                textStyle.color: Color.White
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 8
                textStyle.fontWeight: FontWeight.Bold
            }
            Label {
                text: (player.current.artist ? player.current.artist : "") + (player.current.format ? "  ·  " + player.current.format : "")
                horizontalAlignment: HorizontalAlignment.Fill
                topMargin: 0
                textStyle.textAlign: TextAlign.Center
                textStyle.color: Color.create("#a6ffffff")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.5
            }

            // seek bar
            Container {
                id: bar
                property real w: 1
                property bool dragging: false
                property real dragFrac: 0
                property real frac: dragging ? dragFrac : player.progress
                horizontalAlignment: HorizontalAlignment.Fill
                topMargin: 6
                preferredHeight: 40
                layout: DockLayout {}
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Center
                    preferredHeight: 6
                    background: Color.create("#40ffffff")
                }
                Container {
                    verticalAlignment: VerticalAlignment.Center
                    preferredHeight: 6
                    preferredWidth: Math.max(1, bar.frac * bar.w)
                    background: Color.White
                }
                ImageView {
                    imageSource: "asset:///images/circle_white_s.png"
                    preferredWidth: 24
                    preferredHeight: 24
                    verticalAlignment: VerticalAlignment.Center
                    translationX: bar.frac * bar.w - 12
                }
                attachedObjects: [
                    LayoutUpdateHandler {
                        onLayoutFrameChanged: bar.w = Math.max(1, layoutFrame.width)
                    }
                ]
                onTouch: {
                    var f = Math.max(0, Math.min(1, event.localX / bar.w));
                    if (event.isDown() || event.isMove()) {
                        bar.dragging = true;
                        bar.dragFrac = f;
                    } else if (event.isUp()) {
                        player.seekFraction(f);
                        bar.dragging = false;
                    } else if (event.isCancel()) {
                        bar.dragging = false;
                    }
                }
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                Label {
                    text: player.positionText
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                    textStyle.color: Color.create("#a6ffffff")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 4.8
                }
                Label {
                    text: player.durationText
                    textStyle.color: Color.create("#a6ffffff")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 4.8
                }
            }

            // transport controls
            Container {
                horizontalAlignment: HorizontalAlignment.Center
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                IconButton {
                    icon: "asset:///images/ic_shuffle.png"
                    opacity: player.shuffle ? 1.0 : 0.4
                    size: 80
                    iconSize: 36
                    verticalAlignment: VerticalAlignment.Center
                    onClicked: player.toggleShuffle()
                }
                IconButton {
                    icon: "asset:///images/ic_prev.png"
                    leftMargin: 14
                    size: 88
                    iconSize: 44
                    verticalAlignment: VerticalAlignment.Center
                    onClicked: player.previous()
                }
                IconButton {
                    icon: player.playing ? "asset:///images/ic_pause_dark.png" : "asset:///images/ic_play_dark.png"
                    bgImage: "asset:///images/circle_white.png"
                    leftMargin: 14
                    size: 108
                    iconSize: 50
                    verticalAlignment: VerticalAlignment.Center
                    onClicked: player.toggle()
                }
                IconButton {
                    icon: "asset:///images/ic_next.png"
                    leftMargin: 14
                    size: 88
                    iconSize: 44
                    verticalAlignment: VerticalAlignment.Center
                    onClicked: player.next()
                }
                IconButton {
                    icon: player.repeatMode == 2 ? "asset:///images/ic_repeat_one.png" : "asset:///images/ic_repeat.png"
                    opacity: player.repeatMode == 0 ? 0.4 : 1.0
                    leftMargin: 14
                    size: 80
                    iconSize: 36
                    verticalAlignment: VerticalAlignment.Center
                    onClicked: player.cycleRepeat()
                }
            }
        }
    }
}
