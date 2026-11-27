import bb.cascades 1.3

// Rounded list row card: thumbnail (or icon), title, subtitle, right text / play glyph.
Container {
    id: row
    property string title: ""
    property string subtitle: ""
    property string thumb: ""
    property string icon: ""
    property string rightText: ""
    property bool current: false
    property bool pressed: false

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16
    bottomPadding: 8

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 76
        layout: DockLayout {}
        ImageView {
            imageSource: row.pressed ? "asset:///images/onyx/card_press.amd" : (row.current ? "asset:///images/onyx/card_sel.amd" : "asset:///images/onyx/card.amd")
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: 10
            rightPadding: 16
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            Container {
                verticalAlignment: VerticalAlignment.Center
                preferredWidth: 56
                preferredHeight: 56
                minWidth: 56
                layout: DockLayout {}
                ImageView {
                    visible: row.icon == ""
                    imageSource: row.thumb != "" ? row.thumb : "asset:///images/onyx/o_nocover_t.png"
                    preferredWidth: 56
                    preferredHeight: 56
                    scalingMethod: ScalingMethod.AspectFill
                }
                ImageView {
                    visible: row.icon != ""
                    imageSource: row.icon
                    filterColor: Color.create("#C084FC")
                    preferredWidth: 40
                    preferredHeight: 40
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                }
            }
            Container {
                leftPadding: 14
                verticalAlignment: VerticalAlignment.Center
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                Label {
                    text: row.title
                    bottomMargin: 0
                    textStyle.color: Color.create(row.current ? "#E9D5FF" : "#F5F2FF")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6.2
                    textStyle.fontWeight: FontWeight.Bold
                }
                Label {
                    visible: row.subtitle != ""
                    text: row.subtitle
                    topMargin: 0
                    textStyle.color: Color.create("#A79CC0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5
                }
            }
            Label {
                visible: row.rightText != ""
                text: row.rightText
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#A79CC0")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.2
            }
            ImageView {
                visible: row.rightText == ""
                imageSource: row.current ? "asset:///images/onyx/os_visual.png" : "asset:///images/onyx/os_play.png"
                filterColor: row.current ? Color.create("#F329E8") : Color.create("#A79CC0")
                preferredWidth: 26
                preferredHeight: 26
                verticalAlignment: VerticalAlignment.Center
            }
        }
    }
}
