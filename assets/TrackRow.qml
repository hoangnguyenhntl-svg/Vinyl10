import bb.cascades 1.2

// One row of a track / artist list. Data is passed in from the ListItemComponent.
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
    property string pos: ""          // "", "top", "mid", "bot", "single" -> rounded panel pieces

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 20
    rightPadding: 20
    layout: DockLayout {}

    ImageView {
        visible: row.pos != ""
        imageSource: row.pos != "" ? "asset:///images/panel_" + row.pos + ".amd" : "asset:///images/panel_mid.amd"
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
            imageSource: "asset:///images/row_sel.amd"
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Center
            preferredHeight: 84
            leftPadding: 14
            rightPadding: 18
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }

            Container {
                preferredWidth: 60
                minWidth: 60
                verticalAlignment: VerticalAlignment.Center
                layout: DockLayout {}
                ImageView {
                    visible: row.showThumb || row.current
                    imageSource: row.thumb != "" ? row.thumb : "asset:///images/nocover_t.png"
                    preferredWidth: 56
                    preferredHeight: 56
                    horizontalAlignment: HorizontalAlignment.Left
                    verticalAlignment: VerticalAlignment.Center
                }
                Label {
                    visible: !(row.showThumb || row.current)
                    text: row.number
                    horizontalAlignment: HorizontalAlignment.Left
                    verticalAlignment: VerticalAlignment.Center
                    textStyle.color: Color.create("#80ffffff")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5.5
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
                    textStyle.color: Color.White
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6.5
                    textStyle.fontWeight: FontWeight.Bold
                    bottomMargin: 0
                }
                Label {
                    visible: row.subtitle != ""
                    text: row.subtitle
                    topMargin: 0
                    textStyle.color: Color.create("#99ffffff")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5.5
                }
            }

            Label {
                text: row.rightText
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#99ffffff")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.5
            }
        }
    }
}
