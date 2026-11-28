import bb.cascades 1.3

// One spectrum column, as in the scene mockups: a thin solid bar whose colour follows its
// position across the spectrum (magenta at the bass end -> violet -> cyan at the treble end).
// Bottom aligned, or centred when mirrored. Invisible at level 0 but keeps its width.
Container {
    id: ob
    property int level: 0
    property bool mirrored: false
    property int index: 0
    property string color: ob.mix(ob.index / 23.0)

    function hex2(v) {
        var s = Math.round(v).toString(16);
        return s.length < 2 ? "0" + s : s;
    }
    // #E040FB (0) -> #8B5CF6 (0.5) -> #22D3EE (1)
    function mix(f) {
        if (f < 0.5) {
            var k = f * 2;
            return "#" + ob.hex2(224 - 85 * k) + ob.hex2(64 + 28 * k) + ob.hex2(251 - 5 * k);
        }
        var j = (f - 0.5) * 2;
        return "#" + ob.hex2(139 - 105 * j) + ob.hex2(92 + 119 * j) + ob.hex2(246 - 8 * j);
    }

    verticalAlignment: ob.mirrored ? VerticalAlignment.Center : VerticalAlignment.Bottom
    preferredHeight: Math.max(4, ob.mirrored ? ob.level * 2 : ob.level)
    opacity: ob.level > 0 ? 1.0 : 0.0
    background: Color.create(ob.color)
    layoutProperties: StackLayoutProperties {
        spaceQuota: 1
    }
}
