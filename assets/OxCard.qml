import bb.cascades 1.3

// Rounded card background WITHOUT 9-slice (.amd 9-slices do not render on the Q20).
// Each layer = two overlapping solid bands (a vertical one inset by r left/right and a horizontal
// one inset by r top/bottom) + four corner patches (white quarter disc + solid inner strip,
// tinted with filterColor) that overlap the bands, so there are no seams (1.7.1 showed dark
// hairlines where pieces only touched).
// Optional 2 px border = an outer layer in borderColor with the fill layer inset by 2 px.
// Use as the first child of a DockLayout container.
Container {
    id: cd
    property string color: "#1C1633"
    property string borderColor: ""
    property int radius: 16
    property string outerColor: cd.borderColor != "" ? cd.borderColor : cd.color
    property int ir: cd.radius - 2
    // corner patch images are 40 px with a 32 px arc: display size = r * 1.25
    property int cs: Math.round(cd.radius * 1.25)
    property int ics: Math.round(cd.ir * 1.25)

    horizontalAlignment: HorizontalAlignment.Fill
    verticalAlignment: VerticalAlignment.Fill
    layout: DockLayout {}

    // ---------- outer layer ----------
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        leftPadding: cd.radius
        rightPadding: cd.radius
        layout: DockLayout {}
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: Color.create(cd.outerColor)
        }
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        topPadding: cd.radius
        bottomPadding: cd.radius
        layout: DockLayout {}
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: Color.create(cd.outerColor)
        }
    }
    ImageView {
        imageSource: "asset:///images/onyx/corner_tl.png"
        filterColor: Color.create(cd.outerColor)
        horizontalAlignment: HorizontalAlignment.Left
        verticalAlignment: VerticalAlignment.Top
        preferredWidth: cd.cs
        preferredHeight: cd.cs
        scalingMethod: ScalingMethod.Fill
    }
    ImageView {
        imageSource: "asset:///images/onyx/corner_tr.png"
        filterColor: Color.create(cd.outerColor)
        horizontalAlignment: HorizontalAlignment.Right
        verticalAlignment: VerticalAlignment.Top
        preferredWidth: cd.cs
        preferredHeight: cd.cs
        scalingMethod: ScalingMethod.Fill
    }
    ImageView {
        imageSource: "asset:///images/onyx/corner_bl.png"
        filterColor: Color.create(cd.outerColor)
        horizontalAlignment: HorizontalAlignment.Left
        verticalAlignment: VerticalAlignment.Bottom
        preferredWidth: cd.cs
        preferredHeight: cd.cs
        scalingMethod: ScalingMethod.Fill
    }
    ImageView {
        imageSource: "asset:///images/onyx/corner_br.png"
        filterColor: Color.create(cd.outerColor)
        horizontalAlignment: HorizontalAlignment.Right
        verticalAlignment: VerticalAlignment.Bottom
        preferredWidth: cd.cs
        preferredHeight: cd.cs
        scalingMethod: ScalingMethod.Fill
    }

    // ---------- inner (fill) layer, only with a border ----------
    Container {
        visible: cd.borderColor != ""
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        leftPadding: 2
        rightPadding: 2
        topPadding: 2
        bottomPadding: 2
        layout: DockLayout {}
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: cd.ir
            rightPadding: cd.ir
            layout: DockLayout {}
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create(cd.color)
            }
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            topPadding: cd.ir
            bottomPadding: cd.ir
            layout: DockLayout {}
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create(cd.color)
            }
        }
        ImageView {
            imageSource: "asset:///images/onyx/corner_tl.png"
            filterColor: Color.create(cd.color)
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Top
            preferredWidth: cd.ics
            preferredHeight: cd.ics
            scalingMethod: ScalingMethod.Fill
        }
        ImageView {
            imageSource: "asset:///images/onyx/corner_tr.png"
            filterColor: Color.create(cd.color)
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Top
            preferredWidth: cd.ics
            preferredHeight: cd.ics
            scalingMethod: ScalingMethod.Fill
        }
        ImageView {
            imageSource: "asset:///images/onyx/corner_bl.png"
            filterColor: Color.create(cd.color)
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Bottom
            preferredWidth: cd.ics
            preferredHeight: cd.ics
            scalingMethod: ScalingMethod.Fill
        }
        ImageView {
            imageSource: "asset:///images/onyx/corner_br.png"
            filterColor: Color.create(cd.color)
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Bottom
            preferredWidth: cd.ics
            preferredHeight: cd.ics
            scalingMethod: ScalingMethod.Fill
        }
    }
}
