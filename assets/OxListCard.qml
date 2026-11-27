import bb.cascades 1.3

// List card used by Library (scene 4) and Settings (scene 10):
//   [icon box]  Title            count  /  [icon box] Title + subtitle   >
Container {
    id: lc
    property string icon: ""
    property string text: ""
    property string subtitle: ""
    property string count: ""
    property bool chevron: false
    property bool selected: false
    property bool active: true
    property bool pressedNow: false
    signal clicked()

    horizontalAlignment: HorizontalAlignment.Fill
    preferredHeight: lc.subtitle != "" ? 82 : 70
    layout: DockLayout {}

    ImageView {
        imageSource: lc.pressedNow ? "asset:///images/onyx/card_press.amd" : (lc.selected ? "asset:///images/onyx/card_sel.amd" : "asset:///images/onyx/card.amd")
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        rightPadding: 18
        opacity: lc.active ? 1.0 : 0.4
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight
        }
        // icon box (slightly lighter rounded square on the left)
        Container {
            preferredWidth: 84
            minWidth: 84
            verticalAlignment: VerticalAlignment.Fill
            layout: DockLayout {}
            ImageView {
                imageSource: "asset:///images/onyx/card.amd"
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
            }
            ImageView {
                imageSource: lc.icon
                filterColor: Color.create(lc.selected ? "#D946EF" : "#F5F2FF")
                preferredWidth: 40
                preferredHeight: 40
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
            }
        }
        Container {
            leftPadding: 18
            verticalAlignment: VerticalAlignment.Center
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            Label {
                text: lc.text
                bottomMargin: 0
                textStyle.color: Color.create("#F5F2FF")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 7
                textStyle.fontWeight: FontWeight.Bold
            }
            Label {
                visible: lc.subtitle != ""
                text: lc.subtitle
                topMargin: 0
                textStyle.color: Color.create("#C9C0E0")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.4
            }
        }
        Label {
            visible: lc.count != ""
            text: lc.count
            verticalAlignment: VerticalAlignment.Center
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 6.5
        }
        ImageView {
            visible: lc.chevron
            imageSource: "asset:///images/onyx/o_right.png"
            filterColor: Color.create("#F5F2FF")
            preferredWidth: 30
            preferredHeight: 30
            verticalAlignment: VerticalAlignment.Center
        }
    }
    onTouch: {
        if (!lc.active) return;
        if (event.isDown()) lc.pressedNow = true;
        else if (event.isUp() || event.isCancel()) lc.pressedNow = false;
    }
    gestureHandlers: [
        TapHandler {
            onTapped: if (lc.active) lc.clicked()
        }
    ]
}
