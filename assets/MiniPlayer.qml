import bb.cascades 1.2

// Floating "now playing" bar at the bottom (like the desktop reference's player bar).
Container {
    id: mini
    signal openNow()

    visible: player.hasCurrent
    horizontalAlignment: HorizontalAlignment.Fill
    verticalAlignment: VerticalAlignment.Bottom
    leftPadding: 14
    rightPadding: 14
    bottomPadding: 14

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 104
        layout: DockLayout {}

        ImageView {
            imageSource: "asset:///images/mini_bg.amd"
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Center
            leftPadding: 18
            rightPadding: 12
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
                ImageView {
                    imageSource: player.current.thumb ? player.current.thumb : "asset:///images/nocover_t.png"
                    preferredWidth: 68
                    preferredHeight: 68
                    verticalAlignment: VerticalAlignment.Center
                }
                Container {
                    leftPadding: 16
                    verticalAlignment: VerticalAlignment.Center
                    Label {
                        text: player.current.title ? player.current.title : ""
                        textStyle.color: Color.White
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 6.5
                        textStyle.fontWeight: FontWeight.Bold
                        bottomMargin: 0
                    }
                    Label {
                        text: player.current.artist ? player.current.artist : ""
                        topMargin: 0
                        textStyle.color: Color.create("#99ffffff")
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
                icon: "asset:///images/ic_prev.png"
                size: 64
                iconSize: 34
                verticalAlignment: VerticalAlignment.Center
                onClicked: player.previous()
            }
            IconButton {
                icon: player.playing ? "asset:///images/ic_pause_dark.png" : "asset:///images/ic_play_dark.png"
                bgImage: "asset:///images/circle_white_s.png"
                size: 72
                iconSize: 36
                verticalAlignment: VerticalAlignment.Center
                onClicked: player.toggle()
            }
            IconButton {
                icon: "asset:///images/ic_next.png"
                size: 64
                iconSize: 34
                verticalAlignment: VerticalAlignment.Center
                onClicked: player.next()
            }
        }

        // thin progress line along the bottom edge
        Container {
            id: track
            property real w: 1
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Bottom
            leftPadding: 44
            rightPadding: 44
            bottomPadding: 10
            Container {
                id: line
                property real w: 1
                horizontalAlignment: HorizontalAlignment.Fill
                preferredHeight: 3
                background: Color.create("#33ffffff")
                layout: DockLayout {}
                Container {
                    preferredHeight: 3
                    preferredWidth: Math.max(1, player.progress * line.w)
                    background: Color.White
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
