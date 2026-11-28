import bb.cascades 1.3

// One ray of the "Particles" visualizer (matches the viz_t3 thumbnail: dots bursting out of
// the centre). A thin column centred on the visual and rotated by `angle` about its centre;
// five dots spread outwards with the band's real level (louder = further out), the outer dots
// larger and brighter. Nothing is drawn at level 0.
Container {
    id: op
    property int level: 0          // 0 .. reach (pixels)
    property real angle: 0
    property int r0: 26            // inner empty ring
    property int reach: 110        // max travel beyond r0
    property string color: "#A855F7"
    property real f: Math.min(1, op.level / op.reach)

    horizontalAlignment: HorizontalAlignment.Center
    verticalAlignment: VerticalAlignment.Center
    preferredWidth: 20
    preferredHeight: 2 * (op.r0 + op.reach) + 24
    rotationZ: op.angle
    layout: DockLayout {}
    opacity: op.level > 3 ? 1.0 : 0.0

    ImageView {
        imageSource: "asset:///images/onyx/dot.png"
        filterColor: Color.create(op.color)
        preferredWidth: 7
        preferredHeight: 7
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        translationY: -(op.r0 + op.level * 0.2)
        opacity: 0.45
    }
    ImageView {
        imageSource: "asset:///images/onyx/dot.png"
        filterColor: Color.create(op.color)
        preferredWidth: 9
        preferredHeight: 9
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        translationY: -(op.r0 + op.level * 0.4)
        opacity: 0.6
    }
    ImageView {
        imageSource: "asset:///images/onyx/dot.png"
        filterColor: Color.create(op.color)
        preferredWidth: 11
        preferredHeight: 11
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        translationY: -(op.r0 + op.level * 0.6)
        opacity: 0.75
    }
    ImageView {
        imageSource: "asset:///images/onyx/dot.png"
        filterColor: Color.create(op.color)
        preferredWidth: 13
        preferredHeight: 13
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        translationY: -(op.r0 + op.level * 0.8)
        opacity: 0.9
    }
    ImageView {
        imageSource: "asset:///images/onyx/dot.png"
        filterColor: Color.create(op.f > 0.8 ? "#FFFFFF" : op.color)
        preferredWidth: 16
        preferredHeight: 16
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        translationY: -(op.r0 + op.level)
    }
}
