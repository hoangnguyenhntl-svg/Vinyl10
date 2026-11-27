import bb.cascades 1.3

// One spectrum column (bottom aligned, or centered when mirrored).
Container {
    id: ob
    property int level: 0
    property bool mirrored: false
    property string color: "#F329E8"

    verticalAlignment: ob.mirrored ? VerticalAlignment.Center : VerticalAlignment.Bottom
    preferredHeight: ob.mirrored ? ob.level * 2 : ob.level
    background: Color.create(ob.color)
    layoutProperties: StackLayoutProperties {
        spaceQuota: 1
    }
}
