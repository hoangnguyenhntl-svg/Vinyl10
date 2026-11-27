import bb.cascades 1.2

// Mini-player: [thumb] [ title (tap = Now Playing) ] [▶/❚❚] [▶|]
Container {
    id: mini
    signal openNow()
    visible: player.hasCurrent
    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16
    topPadding: 4

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        background: Color.create("#5E3592")
        leftPadding: 2
        rightPadding: 2
        topPadding: 2
        bottomPadding: 2
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            background: Color.create("#0D0A19")
            leftPadding: 4
            rightPadding: 4
            topPadding: 4
            bottomPadding: 4
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: player.current.thumb ? player.current.thumb : "asset:///images/onyx/o_nocover_t.png"
                preferredWidth: 48
                preferredHeight: 48
                minWidth: 48
                scalingMethod: ScalingMethod.AspectFill
                verticalAlignment: VerticalAlignment.Center
            }
            OxButton {
                leftMargin: 6
                preferredHeight: 48
                small: true
                text: player.current.title ? player.current.title : ""
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                onClicked: mini.openNow()
            }
            OxButton {
                leftMargin: 6
                preferredWidth: 52
                preferredHeight: 48
                small: true
                iconSize: 24
                icon: player.playing ? "asset:///images/onyx/os_pause.png" : "asset:///images/onyx/os_play.png"
                onClicked: player.toggle()
            }
            OxButton {
                leftMargin: 6
                preferredWidth: 52
                preferredHeight: 48
                small: true
                iconSize: 24
                icon: "asset:///images/onyx/os_next.png"
                onClicked: player.next()
            }
        }
    }
}
