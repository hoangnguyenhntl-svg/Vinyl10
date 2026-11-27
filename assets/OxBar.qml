import bb.cascades 1.3

// One spectrum column: rounded caps + vertical violet -> cyan gradient (9-slice spec_bar),
// bottom aligned, or centred when mirrored. Hidden (but keeps its width) at level 0.
ImageView {
    id: ob
    property int level: 0
    property bool mirrored: false
    property string color: ""          // kept for compatibility (gradient is in the image)

    imageSource: "asset:///images/onyx/spec_bar.amd"
    verticalAlignment: ob.mirrored ? VerticalAlignment.Center : VerticalAlignment.Bottom
    preferredHeight: Math.max(12, ob.mirrored ? ob.level * 2 : ob.level)
    opacity: ob.level > 0 ? 1.0 : 0.0
    layoutProperties: StackLayoutProperties {
        spaceQuota: 1
    }
}
