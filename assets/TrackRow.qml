import bb.cascades 1.2

// One row of a track / artist list (pixel theme). Data is passed in from the ListItemComponent.
Container {
    id: row
    property string title: ""
    property string subtitle: ""
    property string rightText: ""
    property string thumb: ""
    property string number: ""
    property bool showThumb: true
    property bool current: false
    property bool pressed: false
    property string pos: ""          // "", "top", "mid", "bot", "single" -> panel pieces

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16
    layout: DockLayout {}

    ImageView {
        visible: row.pos != ""
        imageSource: row.pos != "" ? "asset:///images/px/panel_" + row.pos + ".amd" : "asset:///images/px/panel_mid.amd"
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
    }

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        leftPadding: row.pos != "" ? 8 : 0
        rightPadding: row.pos != "" ? 8 : 0
        topPadding: row.pos == "top" || row.pos == "single" ? 8 : 0
        bottomPadding: row.pos == "bot" || row.pos == "single" ? 8 : 0
        layout: DockLayout {}

        ImageView {
            visible: row.current || row.pressed
            opacity: row.current ? 1.0 : 0.6
            imageSource: "asset:///images/px/row_sel.amd"
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Center
            preferredHeight: 84
            leftPadding: 12
            rightPadding: 16
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }

            Container {
                preferredWidth: 62
                minWidth: 62
                verticalAlignment: VerticalAlignment.Center
                layout: DockLayout {}
                Container {
                    visible: row.showThumb || row.current
                    horizontalAlignment: HorizontalAlignment.Left
                    verticalAlignment: VerticalAlignment.Center
                    background: Color.create("#5E4E74")
                    leftPadding: 3
                    rightPadding: 3
                    topPadding: 3
                    bottomPadding: 3
                    ImageView {
                        imageSource: row.current ? "asset:///images/px/heart_s.png" : (row.thumb != "" ? row.thumb : "asset:///images/px/nocover_t.png")
                        preferredWidth: 50
                        preferredHeight: 50
                        scalingMethod: row.current ? ScalingMethod.AspectFit : ScalingMethod.AspectFill
                    }
                }
                Label {
                    visible: !(row.showThumb || row.current)
                    text: row.number
                    horizontalAlignment: HorizontalAlignment.Left
                    verticalAlignment: VerticalAlignment.Center
                    textStyle.color: Color.create("#7A6C93")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5.5
                    textStyle.fontWeight: FontWeight.Bold
                }
            }

            Container {
                leftPadding: 10
                verticalAlignment: VerticalAlignment.Center
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                Label {
                    text: row.title
                    textStyle.color: Color.create("#3B2E52")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6.5
                    textStyle.fontWeight: FontWeight.Bold
                    bottomMargin: 0
                }
                Label {
                    visible: row.subtitle != ""
                    text: row.subtitle
                    topMargin: 0
                    textStyle.color: Color.create("#7A6C93")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5.5
                }
            }

            Label {
                text: row.rightText
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#7A6C93")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.5
            }
        }
    }
}
