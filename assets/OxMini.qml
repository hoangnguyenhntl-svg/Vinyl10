import bb.cascades 1.3

// Mini-player card: [cover] [title / artist (tap = Now Playing)] [prev] (play) [next]
Container {
    id: mini
    signal openNow()
    property bool pressedNow: false
    visible: player.hasCurrent
    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16
    topPadding: 4

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 76
        layout: DockLayout {}
        ImageView {
            imageSource: mini.pressedNow ? "asset:///images/onyx/card_press.amd" : "asset:///images/onyx/card_sel.amd"
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: 10
            rightPadding: 8
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            // cover + titles: tap opens Now Playing
            Container {
                verticalAlignment: VerticalAlignment.Center
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                ImageView {
                    imageSource: player.current.thumb ? player.current.thumb : "asset:///images/onyx/o_nocover_t.png"
                    preferredWidth: 56
                    preferredHeight: 56
                    minWidth: 56
                    scalingMethod: ScalingMethod.AspectFill
                    verticalAlignment: VerticalAlignment.Center
                }
                Container {
                    leftPadding: 12
                    verticalAlignment: VerticalAlignment.Center
                    Label {
                        text: player.current.title ? player.current.title : ""
                        bottomMargin: 0
                        textStyle.color: Color.create("#F5F2FF")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5.8
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    Label {
                        text: player.current.artist ? player.current.artist : ""
                        topMargin: 0
                        textStyle.color: Color.create("#A79CC0")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 4.8
                    }
                }
                onTouch: {
                    if (event.isDown()) mini.pressedNow = true;
                    else if (event.isUp() || event.isCancel()) mini.pressedNow = false;
                }
                gestureHandlers: [
                    TapHandler {
                        onTapped: mini.openNow()
                    }
                ]
            }
            OxButton {
                flat: true
                preferredWidth: 56
                preferredHeight: 60
                verticalAlignment: VerticalAlignment.Center
                iconSize: 30
                icon: "asset:///images/onyx/o_prev.png"
                onClicked: player.previous()
            }
            OxButton {
                round: true
                preferredWidth: 64
                preferredHeight: 60
                verticalAlignment: VerticalAlignment.Center
                iconSize: 28
                iconColor: "#FFFFFF"
                icon: player.playing ? "asset:///images/onyx/o_pause.png" : "asset:///images/onyx/o_play.png"
                onClicked: player.toggle()
            }
            OxButton {
                flat: true
                preferredWidth: 56
                preferredHeight: 60
                verticalAlignment: VerticalAlignment.Center
                iconSize: 30
                icon: "asset:///images/onyx/o_next.png"
                onClicked: player.next()
            }
        }
    }
}
