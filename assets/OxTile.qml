import bb.cascades 1.3

// Home shortcut tile (scene 1): rounded card, violet icon, label, count.
Container {
    id: tl
    property string icon: ""
    property string text: ""
    property string count: ""
    property bool pressedNow: false
    signal clicked()

    preferredHeight: 136
    horizontalAlignment: HorizontalAlignment.Fill
    layout: DockLayout {}

    ImageView {
        imageSource: tl.pressedNow ? "asset:///images/onyx/card_press.amd" : "asset:///images/onyx/card.amd"
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        ImageView {
            imageSource: tl.icon
            filterColor: Color.create("#D946EF")
            preferredWidth: 46
            preferredHeight: 46
            horizontalAlignment: HorizontalAlignment.Center
        }
        Label {
            text: tl.text
            topMargin: 4
            bottomMargin: 0
            horizontalAlignment: HorizontalAlignment.Center
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 6
            textStyle.fontWeight: FontWeight.Bold
        }
        Label {
            text: tl.count
            topMargin: 0
            horizontalAlignment: HorizontalAlignment.Center
            textStyle.color: Color.create("#C9C0E0")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 5.4
        }
    }
    onTouch: {
        if (event.isDown()) tl.pressedNow = true;
        else if (event.isUp() || event.isCancel()) tl.pressedNow = false;
    }
    gestureHandlers: [
        TapHandler {
            onTapped: tl.clicked()
        }
    ]
}
