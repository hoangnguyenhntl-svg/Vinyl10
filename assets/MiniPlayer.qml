import bb.cascades 1.2

// "Feeling" bar of the pixel theme: rounded pill with the current track and quick controls.
// Placed inside a vertical StackLayout (it takes no space while nothing is playing).
Container {
    id: mini
    signal openNow()

    visible: player.hasCurrent
    horizontalAlignment: HorizontalAlignment.Fill
    verticalAlignment: VerticalAlignment.Bottom
    leftPadding: 14
    rightPadding: 14
    topPadding: 6
    bottomPadding: 8

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 84
        layout: DockLayout {}

        ImageView {
            imageSource: "asset:///images/px/pill.amd"
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Center
            leftPadding: 18
            rightPadding: 14
            bottomPadding: 4
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }

            Container {
                verticalAlignment: VerticalAlignment.Center
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                Container {
                    verticalAlignment: VerticalAlignment.Center
                    background: Color.create("#5E4E74")
                    leftPadding: 3
                    rightPadding: 3
                    topPadding: 3
                    bottomPadding: 3
                    ImageView {
                        imageSource: player.current.thumb ? player.current.thumb : "asset:///images/px/nocover_t.png"
                        preferredWidth: 50
                        preferredHeight: 50
                    }
                }
                Container {
                    leftPadding: 14
                    verticalAlignment: VerticalAlignment.Center
                    Label {
                        text: player.current.title ? player.current.title : ""
                        textStyle.color: Color.create("#3B2E52")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 6.5
                        textStyle.fontWeight: FontWeight.Bold
                        bottomMargin: 0
                    }
                    Label {
                        text: player.current.artist ? player.current.artist : ""
                        topMargin: 0
                        textStyle.color: Color.create("#7A6C93")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5.5
                    }
                }
                gestureHandlers: [
                    TapHandler {
                        onTapped: mini.openNow()
                    }
                ]
            }

            IconButton {
                icon: player.playing ? "asset:///images/px/g_pause.png" : "asset:///images/px/g_play.png"
                size: 64
                iconSize: 44
                verticalAlignment: VerticalAlignment.Center
                onClicked: player.toggle()
            }
            IconButton {
                icon: "asset:///images/px/g_next.png"
                size: 64
                iconSize: 44
                verticalAlignment: VerticalAlignment.Center
                onClicked: player.next()
            }
        }

        // pink progress line along the bottom edge
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Bottom
            leftPadding: 30
            rightPadding: 30
            bottomPadding: 9
            Container {
                id: line
                property real w: 1
                horizontalAlignment: HorizontalAlignment.Fill
                preferredHeight: 4
                background: Color.create("#E8DEF1")
                layout: DockLayout {}
                Container {
                    preferredHeight: 4
                    preferredWidth: Math.max(1, player.progress * line.w)
                    background: Color.create("#F29BB5")
                }
                attachedObjects: [
                    LayoutUpdateHandler {
                        onLayoutFrameChanged: line.w = layoutFrame.width
                    }
                ]
            }
        }
    }
}
