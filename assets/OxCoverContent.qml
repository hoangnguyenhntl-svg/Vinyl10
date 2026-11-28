import bb.cascades 1.3

// Active Frame content (app switcher / lock screen): now playing card.
// Same idea as Weather10 (G:\Muzix app bb10\app.bar), which shows on the Q20 lock screen through
// Application.setCover(MultiCover{High, Medium}) - it uses no Hub/notification API.
Container {
    id: cv
    property bool compact: false
    property int barsH: cv.compact ? 34 : 56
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
            preferredWidth: 120
            preferredHeight: 120
            horizontalAlignment: HorizontalAlignment.Center
            scalingMethod: ScalingMethod.AspectFit
        }

        Container {
            verticalAlignment: VerticalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
        }
        // live real spectrum (player.coverLevels is only filled while the app is minimised)
        Container {
            visible: player.coverLevels.length > 0
            topMargin: 8
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: cv.barsH
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            Container {
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 0 ? player.coverLevels[0] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#E040FB")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 1 ? player.coverLevels[1] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#D942FB")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 2 ? player.coverLevels[2] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#D145FA")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 3 ? player.coverLevels[3] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#CA47FA")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 4 ? player.coverLevels[4] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#C24AF9")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 5 ? player.coverLevels[5] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#BB4CF9")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 6 ? player.coverLevels[6] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#B44FF8")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 7 ? player.coverLevels[7] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#AC51F8")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 8 ? player.coverLevels[8] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#A553F8")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 9 ? player.coverLevels[9] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#9D56F7")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 10 ? player.coverLevels[10] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#9658F7")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 11 ? player.coverLevels[11] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#8F5BF6")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 12 ? player.coverLevels[12] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#8661F6")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 13 ? player.coverLevels[13] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#7D6CF5")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 14 ? player.coverLevels[14] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#7476F4")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 15 ? player.coverLevels[15] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#6B80F4")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 16 ? player.coverLevels[16] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#628BF3")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 17 ? player.coverLevels[17] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#5995F2")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 18 ? player.coverLevels[18] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#509FF1")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 19 ? player.coverLevels[19] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#47AAF1")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 20 ? player.coverLevels[20] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#3DB4F0")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 21 ? player.coverLevels[21] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#34BEEF")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 22 ? player.coverLevels[22] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#2BC9EF")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            Container {
                leftMargin: 3
                verticalAlignment: VerticalAlignment.Bottom
                preferredHeight: Math.max(2, Math.round(Math.pow((player.coverLevels.length > 23 ? player.coverLevels[23] : 0) / 255.0, 1.7) * cv.barsH))
                background: Color.create("#22D3EE")
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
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
