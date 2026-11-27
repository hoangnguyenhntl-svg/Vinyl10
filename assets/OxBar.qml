import bb.cascades 1.3

// One spectrum column: rounded caps (white images tinted with filterColor) around a solid body.
// Colour follows the height, violet (low) -> cyan (high), like the UI kit.
// Bottom aligned, or centred when mirrored. Invisible at level 0 but keeps its width.
Container {
    id: ob
    property int level: 0
    property bool mirrored: false
    property int maxLevel: 72
    property string color: ""          // unused, kept for compatibility
    property int h: Math.max(10, ob.mirrored ? ob.level * 2 : ob.level)
    property string tint: ob.mix(Math.min(1.0, ob.level / Math.max(1, ob.maxLevel)))

    function hex2(v) {
        var s = Math.round(v).toString(16);
        return s.length < 2 ? "0" + s : s;
    }
    // #7C3AED -> #00DDF5
    function mix(f) {
        return "#" + ob.hex2(124 - 124 * f) + ob.hex2(58 + 163 * f) + ob.hex2(237 + 8 * f);
    }

    verticalAlignment: ob.mirrored ? VerticalAlignment.Center : VerticalAlignment.Bottom
    preferredHeight: ob.h
    opacity: ob.level > 0 ? 1.0 : 0.0
    layoutProperties: StackLayoutProperties {
        spaceQuota: 1
    }

    ImageView {
        imageSource: "asset:///images/onyx/cap_top.png"
        filterColor: Color.create(ob.tint)
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 4
        scalingMethod: ScalingMethod.Fill
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create(ob.tint)
        layoutProperties: StackLayoutProperties {
            spaceQuota: 1
        }
    }
    ImageView {
        imageSource: "asset:///images/onyx/cap_bottom.png"
        filterColor: Color.create(ob.tint)
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 4
        scalingMethod: ScalingMethod.Fill
    }
}
