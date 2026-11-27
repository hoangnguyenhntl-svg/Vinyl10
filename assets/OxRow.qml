import bb.cascades 1.2

// Bordered list row: thumbnail (or icon), title, subtitle, right text / play glyph.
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
        background: row.current ? Color.create("#A855F7") : (row.pressed ? Color.create("#00DDF5") : Color.create("#5E3592"))
        leftPadding: 2
        rightPadding: 2
        topPadding: 2
        bottomPadding: 2
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            background: row.current ? Color.create("#2A1A4A") : Color.create("#191329")
            preferredHeight: 68
            leftPadding: 8
            rightPadding: 14
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            Container {
                verticalAlignment: VerticalAlignment.Center
                preferredWidth: 52
                preferredHeight: 52
                minWidth: 52
                layout: DockLayout {}
                ImageView {
                    visible: row.icon == ""
                    imageSource: row.thumb != "" ? row.thumb : "asset:///images/onyx/o_nocover_t.png"
                    preferredWidth: 52
                    preferredHeight: 52
                    scalingMethod: ScalingMethod.AspectFill
                }
                ImageView {
                    visible: row.icon != ""
                    imageSource: row.icon
                    filterColor: Color.create("#A855F7")
                    preferredWidth: 40
                    preferredHeight: 40
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                }
            }
            Container {
                leftPadding: 12
                verticalAlignment: VerticalAlignment.Center
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                Label {
                    text: row.title
                    bottomMargin: 0
                    textStyle.color: Color.create("#F5F2FF")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6.2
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
                imageSource: "asset:///images/onyx/os_play.png"
                filterColor: row.current ? Color.create("#F329E8") : Color.create("#F5F2FF")
                preferredWidth: 22
                preferredHeight: 22
                verticalAlignment: VerticalAlignment.Center
            }
        }
    }
}
