import bb.cascades 1.2

// Round touch target with an optional circular background image.
Container {
    id: root
    property string icon: ""
    property int size: 72
    property int iconSize: 40
    property string bgImage: ""
    signal clicked()

    preferredWidth: size
    preferredHeight: size
    minWidth: size
    minHeight: size
    maxWidth: size
    maxHeight: size
    layout: DockLayout {}

    Container {
    id: inner
    horizontalAlignment: HorizontalAlignment.Fill
    verticalAlignment: VerticalAlignment.Fill
    layout: DockLayout {}
    ImageView {
        visible: root.bgImage != ""
        imageSource: root.bgImage != "" ? root.bgImage : "asset:///images/circle_glass.png"
        preferredWidth: root.size
        preferredHeight: root.size
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
    }
    ImageView {
        imageSource: root.icon
        preferredWidth: root.iconSize
        preferredHeight: root.iconSize
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
    }
    }

    onTouch: {
        if (event.isDown()) inner.opacity = 0.55
        else if (event.isUp() || event.isCancel()) inner.opacity = 1.0
    }
    gestureHandlers: [
        TapHandler {
            onTapped: root.clicked()
        }
    ]
}
