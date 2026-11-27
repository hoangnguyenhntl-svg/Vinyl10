import bb.cascades 1.3

// Now Playing (spec): cover ~250 px, title, artist, spectrum, seek,
// shuffle / prev / play / next / repeat, favourite / +List / LRC / EQ.
Page {
    id: pg
    property variant nav
    property string tabName: "player"
    property real areaH: 330
    property int coverSize: Math.max(120, Math.min(250, Math.round(pg.areaH - 72)))
    actionBarVisibility: ChromeVisibility.Hidden

    // previous / next only in the player context (spec), plus the global Space/S/R/V
    shortcuts: [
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
        background: pageBg.imagePaint
        attachedObjects: [
            ImagePaintDefinition {
                id: pageBg
                imageSource: "asset:///images/onyx/bg.png"
            }
        ]
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill

        OxHeader {
            titleImage: "asset:///images/onyx/h_now.png"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        // cover + title (takes the free height)
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            topPadding: 10
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            attachedObjects: [
                LayoutUpdateHandler {
                    onLayoutFrameChanged: pg.areaH = layoutFrame.height
                }
            ]
            Container {
                horizontalAlignment: HorizontalAlignment.Center
                background: Color.create("#A855F7")
                leftPadding: 3
                rightPadding: 3
                topPadding: 3
                bottomPadding: 3
                ImageView {
                    imageSource: player.current.cover ? player.current.cover : "asset:///images/onyx/o_nocover.png"
                    preferredWidth: pg.coverSize
                    preferredHeight: pg.coverSize
                    scalingMethod: ScalingMethod.AspectFill
                }
            }
            Label {
                text: player.current.title ? player.current.title : ""
                topMargin: 8
                bottomMargin: 0
                horizontalAlignment: HorizontalAlignment.Center
                maxWidth: 680
                textStyle.color: Color.create("#F5F2FF")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 7
                textStyle.fontWeight: FontWeight.Bold
            }
            Label {
                text: (player.current.artist ? player.current.artist : "") + (player.current.format ? " · " + player.current.format : "")
                topMargin: 0
                horizontalAlignment: HorizontalAlignment.Center
                maxWidth: 680
                textStyle.color: Color.create("#A79CC0")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.2
            }
        }

        // real spectrum strip
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            OxSpectrum {
                maxH: 56
                active: pg.nav ? pg.nav.top == pg : true
            }
        }

        OxSeek {
            topMargin: 2
        }

        // transport
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 4
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            OxButton {
                preferredHeight: 76
                flat: true
                iconSize: 40
                icon: "asset:///images/onyx/o_shuffle.png"
                iconColor: player.shuffle ? "#00DDF5" : "#F5F2FF"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.toggleShuffle()
            }
            OxButton {
                leftMargin: 6
                preferredHeight: 76
                flat: true
                iconSize: 40
                icon: "asset:///images/onyx/o_prev.png"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.previous()
            }
            OxButton {
                leftMargin: 6
                preferredHeight: 76
                round: true
                iconSize: 36
                iconColor: "#FFFFFF"
                icon: player.playing ? "asset:///images/onyx/o_pause.png" : "asset:///images/onyx/o_play.png"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.toggle()
            }
            OxButton {
                leftMargin: 6
                preferredHeight: 76
                flat: true
                iconSize: 40
                icon: "asset:///images/onyx/o_next.png"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.next()
            }
            OxButton {
                leftMargin: 6
                preferredHeight: 76
                flat: true
                iconSize: 40
                icon: player.repeatMode == 2 ? "asset:///images/onyx/o_repeat1.png" : "asset:///images/onyx/o_repeat.png"
                iconColor: player.repeatMode != 0 ? "#00DDF5" : "#F5F2FF"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.cycleRepeat()
            }
        }

        // favourite / +List / LRC / EQ (List, LRC and EQ come in later milestones: disabled look)
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 6
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            OxButton {
                small: true
                preferredHeight: 48
                iconSize: 26
                icon: player.currentFavorite ? "asset:///images/onyx/os_heart.png" : "asset:///images/onyx/os_heart_off.png"
                iconColor: player.currentFavorite ? "#F329E8" : "#F5F2FF"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: player.toggleFavorite(player.current.path)
            }
            OxButton {
                leftMargin: 6
                small: true
                preferredHeight: 48
                iconSize: 26
                icon: "asset:///images/onyx/os_queue.png"
                text: "Hàng đợi"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: pg.nav.openQueue()
            }
            OxButton {
                leftMargin: 6
                small: true
                preferredHeight: 48
                text: "LRC"
                active: false
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            OxButton {
                leftMargin: 6
                small: true
                preferredHeight: 48
                text: "EQ"
                active: false
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
        }

        OxNav {
            current: "player"
            onTab: pg.nav.goTab(name)
        }
    }
}
