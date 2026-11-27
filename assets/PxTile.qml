import bb.cascades 1.2

// One square button of the bottom tile strip: pixel icon + pixel label.
Container {
    id: tile
    property string icon: ""
    property string label: ""
    property bool selected: false
    signal clicked()

    horizontalAlignment: HorizontalAlignment.Fill
    preferredHeight: 84
    layout: DockLayout {}

    ImageView {
        imageSource: tile.selected ? "asset:///images/px/tile_sel.amd" : "asset:///images/px/tile.amd"
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
    }
    Container {
        id: inner
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        ImageView {
            imageSource: tile.icon
            horizontalAlignment: HorizontalAlignment.Center
        }
        ImageView {
            imageSource: tile.label
            topMargin: 2
            horizontalAlignment: HorizontalAlignment.Center
        }
    }

    onTouch: {
        if (event.isDown()) inner.opacity = 0.55
        else if (event.isUp() || event.isCancel()) inner.opacity = 1.0
    }
    gestureHandlers: [
        TapHandler {
            onTapped: tile.clicked()
        }
    ]
}
