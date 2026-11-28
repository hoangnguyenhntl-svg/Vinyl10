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
        preferredHeight: 104
        layout: DockLayout {}
        OxCard {
            color: "#1E1838"
            borderColor: mini.pressedNow ? "#00DDF5" : "#6D4BC4"
            radius: 20
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: 14
            rightPadding: 14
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
                    imageSource: player.current.cover ? player.current.cover : "asset:///images/onyx/o_nocover.png"
                    preferredWidth: 80
                    preferredHeight: 80
                    minWidth: 80
                    scalingMethod: ScalingMethod.AspectFit
                    verticalAlignment: VerticalAlignment.Center
                }
                Container {
                    leftPadding: 18
                    verticalAlignment: VerticalAlignment.Center
                    Label {
                        text: player.current.title ? player.current.title : ""
                        bottomMargin: 0
                        textStyle.color: Color.create("#F5F2FF")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 7
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    Label {
                        text: player.current.artist ? player.current.artist : ""
                        topMargin: 0
                        textStyle.color: Color.create("#A79CC0")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5.8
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
                round: true
                preferredWidth: 84
                preferredHeight: 76
                verticalAlignment: VerticalAlignment.Center
                iconSize: 34
                iconColor: "#FFFFFF"
                icon: player.playing ? "asset:///images/onyx/o_pause.png" : "asset:///images/onyx/o_play.png"
                onClicked: player.toggle()
            }
            OxButton {
                flat: true
                preferredWidth: 70
                preferredHeight: 76
                verticalAlignment: VerticalAlignment.Center
                iconSize: 38
                icon: "asset:///images/onyx/o_next.png"
                onClicked: player.next()
            }
        }
    }
}
