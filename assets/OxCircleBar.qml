import bb.cascades 1.3

// One radial bar of the Circle visualizer: centred in a DockLayout, pushed out to `radius`
// and rotated about the circle centre (pivot is relative to the node centre).
Container {
    id: cb
    property int level: 0
    property real angle: 0
    property int radius: 80
    property string color: "#A855F7"
    property int h: Math.max(6, cb.level)

    horizontalAlignment: HorizontalAlignment.Center
    verticalAlignment: VerticalAlignment.Center
    preferredWidth: 7
    preferredHeight: cb.h
    background: Color.create(cb.color)
    translationY: -(cb.radius + cb.h / 2)
    pivotY: cb.radius + cb.h / 2
    rotationZ: cb.angle
}
