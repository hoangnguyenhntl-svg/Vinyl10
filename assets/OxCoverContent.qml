import bb.cascades 1.3

// Active Frame content (app switcher / lock screen): now playing card.
// Same idea as Weather10 (G:\Muzix app bb10\app.bar), which shows on the Q20 lock screen through
// Application.setCover(MultiCover{High, Medium}) - it uses no Hub/notification API.
Container {
    id: cv
    property bool compact: false
    background: Color.create("#0D0A19")
    horizontalAlignment: HorizontalAlignment.Fill
    verticalAlignment: VerticalAlignment.Fill
    layout: DockLayout {}

    // blurred cover background (stored by the scanner) or the app background
    ImageView {
        imageSource: player.current.bg ? player.current.bg : "asset:///images/onyx/bg.png"
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        scalingMethod: ScalingMethod.AspectFill
        opacity: 0.85
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create("#66000000")
    }

    // nothing playing: logo + name
    Container {
        visible: !player.hasCurrent
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        ImageView {
            imageSource: "asset:///images/onyx/logo.png"
            preferredWidth: cv.compact ? 56 : 80
            preferredHeight: cv.compact ? 56 : 80
            horizontalAlignment: HorizontalAlignment.Center
        }
        Label {
            text: "ONYX Music"
            horizontalAlignment: HorizontalAlignment.Center
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: cv.compact ? 5.5 : 7
            textStyle.fontWeight: FontWeight.Bold
        }
    }

    // now playing
    Container {
        visible: player.hasCurrent
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        leftPadding: 12
        rightPadding: 12
        topPadding: 12
        bottomPadding: 12

        Container {
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: "asset:///images/onyx/logo.png"
                preferredWidth: 28
                preferredHeight: 28
                verticalAlignment: VerticalAlignment.Center
            }
            Label {
                text: player.playing ? "Đang phát" : "Tạm dừng"
                leftMargin: 8
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create(player.playing ? "#22E5F2" : "#C9C0E0")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 4.6
            }
        }

        ImageView {
            visible: !cv.compact
            topMargin: 10
            imageSource: player.current.cover ? player.current.cover : "asset:///images/onyx/o_nocover.png"
            preferredWidth: 150
            preferredHeight: 150
            horizontalAlignment: HorizontalAlignment.Center
            scalingMethod: ScalingMethod.AspectFit
        }

        Container {
            verticalAlignment: VerticalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
        }

        Label {
            text: player.current.title ? player.current.title : ""
            bottomMargin: 0
            multiline: cv.compact
            textStyle.color: Color.create("#FFFFFF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: cv.compact ? 6 : 6.5
            textStyle.fontWeight: FontWeight.Bold
        }
        Label {
            text: player.current.artist ? player.current.artist : ""
            topMargin: 0
            textStyle.color: Color.create("#E6DFFF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 5
        }
        // progress
        Container {
            topMargin: 6
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: 5
            background: Color.create("#55FFFFFF")
            layout: DockLayout {}
            attachedObjects: [
                LayoutUpdateHandler {
                    id: bar
                }
            ]
            Container {
                preferredHeight: 5
                preferredWidth: Math.max(1, player.progress * bar.layoutFrame.width)
                background: Color.create("#E040FB")
            }
        }
    }
}
