import bb.cascades 1.3

// Visualizer mode thumbnail (ChatGPT tile art); cyan frame when selected.
Container {
    id: vt
    property string image: ""
    property bool selected: false
    signal clicked()

    preferredWidth: 132
    preferredHeight: 132
    layout: DockLayout {}

    OxCard {
        visible: vt.selected
        color: "#00DDF5"
        radius: 20
    }
    ImageView {
        imageSource: vt.image
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        preferredWidth: 124
        preferredHeight: 124
        opacity: vt.selected ? 1.0 : 0.75
    }
    gestureHandlers: [
        TapHandler {
            onTapped: vt.clicked()
        }
    ]
}
