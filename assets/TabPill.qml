import bb.cascades 1.2

Container {
    id: root
    property string label: ""
    property bool selected: false
    signal clicked()

    preferredHeight: 64
    horizontalAlignment: HorizontalAlignment.Fill
    layout: DockLayout {}

    ImageView {
        visible: root.selected
        imageSource: "asset:///images/pill_sel.amd"
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
    }
    Label {
        text: root.label
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        textStyle.color: root.selected ? Color.White : Color.create("#99ffffff")
        textStyle.fontSize: FontSize.PointValue
        textStyle.fontSizeValue: 6
        textStyle.fontWeight: root.selected ? FontWeight.Bold : FontWeight.Normal
    }

    gestureHandlers: [
        TapHandler {
            onTapped: root.clicked()
        }
    ]
}
