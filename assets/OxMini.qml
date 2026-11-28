import bb.cascades 1.4

// Mini-player card: [cover] [title / artist (tap = Now Playing)] [prev] (play) [next]
// big: true = the large Home version (sits right under the recent covers).
Container {
    id: mini
    signal openNow()
    property bool pressedNow: false
    property bool big: false
    property int cardH: mini.big ? 140 : 104
    property int coverS: mini.big ? 112 : 80
    property int playS: mini.big ? 88 : 76
    visible: player.hasCurrent
    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16
    topPadding: 4

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: mini.cardH
        layout: DockLayout {}
        OxCard {
            color: "#1E1838"
            borderColor: mini.pressedNow ? "#00DDF5" : "#6D4BC4"
            radius: mini.big ? 24 : 20
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: mini.big ? 16 : 14
            rightPadding: 10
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
                    preferredWidth: mini.coverS
                    preferredHeight: mini.coverS
                    minWidth: mini.coverS
                    scalingMethod: ScalingMethod.AspectFit
                    verticalAlignment: VerticalAlignment.Center
                }
                Container {
                    leftPadding: 16
                    verticalAlignment: VerticalAlignment.Center
                    Label {
                        text: player.current.title ? player.current.title : ""
                        bottomMargin: 0
                        multiline: mini.big
                        textStyle.color: Color.create("#F5F2FF")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: mini.big ? 7.8 : 7
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    Label {
                        text: player.current.artist ? player.current.artist : ""
                        topMargin: 0
                        textStyle.color: Color.create("#A79CC0")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: mini.big ? 6.4 : 5.8
                    }
                }
                // trackpad: focus the title area, click = open Now Playing
                navigation.focusPolicy: NavigationFocusPolicy.Focusable
                navigation.defaultHighlightEnabled: true
                eventHandlers: [
                    TrackpadHandler {
                        onTrackpad: {
                            if (event.trackpadEventType == TrackpadEventType.Press) mini.openNow();
                        }
                    }
                ]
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
                preferredWidth: mini.big ? 66 : 56
                preferredHeight: mini.playS
                verticalAlignment: VerticalAlignment.Center
                iconSize: mini.big ? 40 : 34
                icon: "asset:///images/onyx/o_prev.png"
                onClicked: player.previous()
            }
            OxButton {
                round: true
                preferredWidth: mini.playS + 6
                preferredHeight: mini.playS
                verticalAlignment: VerticalAlignment.Center
                iconSize: mini.big ? 40 : 34
                iconColor: "#FFFFFF"
                icon: player.playing ? "asset:///images/onyx/o_pause.png" : "asset:///images/onyx/o_play.png"
                onClicked: player.toggle()
            }
            OxButton {
                flat: true
                preferredWidth: mini.big ? 66 : 56
                preferredHeight: mini.playS
                verticalAlignment: VerticalAlignment.Center
                iconSize: mini.big ? 40 : 34
                icon: "asset:///images/onyx/o_next.png"
                onClicked: player.next()
            }
        }
    }
}
