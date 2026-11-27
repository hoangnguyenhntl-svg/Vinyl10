import bb.cascades 1.2

// "LABEL  ♥♥♥♡♡" stat row (value 0..5)
Container {
    id: hr
    property string label: ""
    property int value: 0
    property int labelWidth: 140
    property string on: "asset:///images/px/g_heart_on.png"
    property string off: "asset:///images/px/g_heart_off.png"
    property int heartSize: 28

    layout: StackLayout {
        orientation: LayoutOrientation.LeftToRight
    }

    Container {
        preferredWidth: hr.labelWidth
        minWidth: hr.labelWidth
        verticalAlignment: VerticalAlignment.Center
        ImageView {
            imageSource: hr.label
        }
    }
    ImageView {
        verticalAlignment: VerticalAlignment.Center
        preferredWidth: hr.heartSize
        preferredHeight: hr.heartSize
        imageSource: hr.value >= 1 ? hr.on : hr.off
    }
    ImageView {
        leftMargin: 4
        verticalAlignment: VerticalAlignment.Center
        preferredWidth: hr.heartSize
        preferredHeight: hr.heartSize
        imageSource: hr.value >= 2 ? hr.on : hr.off
    }
    ImageView {
        leftMargin: 4
        verticalAlignment: VerticalAlignment.Center
        preferredWidth: hr.heartSize
        preferredHeight: hr.heartSize
        imageSource: hr.value >= 3 ? hr.on : hr.off
    }
    ImageView {
        leftMargin: 4
        verticalAlignment: VerticalAlignment.Center
        preferredWidth: hr.heartSize
        preferredHeight: hr.heartSize
        imageSource: hr.value >= 4 ? hr.on : hr.off
    }
    ImageView {
        leftMargin: 4
        verticalAlignment: VerticalAlignment.Center
        preferredWidth: hr.heartSize
        preferredHeight: hr.heartSize
        imageSource: hr.value >= 5 ? hr.on : hr.off
    }
}
