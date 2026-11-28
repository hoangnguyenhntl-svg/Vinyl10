import bb.cascades 1.3

// Rounded card background WITHOUT 9-slice (.amd 9-slices did not render on the Q20, 1.7.0 photos).
// Solid colour body + four white quarter-disc corner images tinted with filterColor.
// Optional 2 px border: an outer card in borderColor with the fill card inset by 2 px.
// Use as the first child of a DockLayout container, with Fill alignments.
Container {
    id: cd
    property string color: "#1C1633"
    property string borderColor: ""
    property int radius: 16
    property int ir: cd.borderColor != "" ? cd.radius - 2 : cd.radius
    property string fill: cd.borderColor != "" ? cd.borderColor : cd.color

    horizontalAlignment: HorizontalAlignment.Fill
    verticalAlignment: VerticalAlignment.Fill
    layout: DockLayout {}

    // outer layer (border colour, or the fill when there is no border)
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: cd.radius
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_tl.png"
                filterColor: Color.create(cd.fill)
                preferredWidth: cd.radius
                preferredHeight: cd.radius
                minWidth: cd.radius
                scalingMethod: ScalingMethod.Fill
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create(cd.fill)
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_tr.png"
                filterColor: Color.create(cd.fill)
                preferredWidth: cd.radius
                preferredHeight: cd.radius
                minWidth: cd.radius
                scalingMethod: ScalingMethod.Fill
            }
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: Color.create(cd.fill)
            layoutProperties: StackLayoutProperties { spaceQuota: 1 }
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: cd.radius
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_bl.png"
                filterColor: Color.create(cd.fill)
                preferredWidth: cd.radius
                preferredHeight: cd.radius
                minWidth: cd.radius
                scalingMethod: ScalingMethod.Fill
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create(cd.fill)
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_br.png"
                filterColor: Color.create(cd.fill)
                preferredWidth: cd.radius
                preferredHeight: cd.radius
                minWidth: cd.radius
                scalingMethod: ScalingMethod.Fill
            }
        }
    }

    // inner layer (fill), only when there is a border
    Container {
        visible: cd.borderColor != ""
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        leftPadding: 2
        rightPadding: 2
        topPadding: 2
        bottomPadding: 2
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: cd.ir
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_tl.png"
                filterColor: Color.create(cd.color)
                preferredWidth: cd.ir
                preferredHeight: cd.ir
                minWidth: cd.ir
                scalingMethod: ScalingMethod.Fill
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create(cd.color)
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_tr.png"
                filterColor: Color.create(cd.color)
                preferredWidth: cd.ir
                preferredHeight: cd.ir
                minWidth: cd.ir
                scalingMethod: ScalingMethod.Fill
            }
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: Color.create(cd.color)
            layoutProperties: StackLayoutProperties { spaceQuota: 1 }
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: cd.ir
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_bl.png"
                filterColor: Color.create(cd.color)
                preferredWidth: cd.ir
                preferredHeight: cd.ir
                minWidth: cd.ir
                scalingMethod: ScalingMethod.Fill
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create(cd.color)
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
            }
            ImageView {
                imageSource: "asset:///images/onyx/corner_br.png"
                filterColor: Color.create(cd.color)
                preferredWidth: cd.ir
                preferredHeight: cd.ir
                minWidth: cd.ir
                scalingMethod: ScalingMethod.Fill
            }
        }
    }
}
