import bb.cascades 1.3

// Seek bar: grey track, magenta played part and square knob; touch/drag to seek. Times below.
Container {
    id: sk
    property real w: 1
    property bool dragging: false
    property real dragFrac: 0
    property real frac: dragging ? dragFrac : player.progress

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16

    Container {
        id: bar
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 34
        layout: DockLayout {}
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Center
            preferredHeight: 6
            background: Color.create("#2E2650")
        }
        Container {
            verticalAlignment: VerticalAlignment.Center
            preferredHeight: 6
            preferredWidth: Math.max(1, sk.frac * sk.w)
            background: Color.create("#C026D3")
        }
        // round knob (gradient circle)
        ImageView {
            verticalAlignment: VerticalAlignment.Center
            imageSource: "asset:///images/onyx/play_circle.png"
            preferredWidth: 24
            preferredHeight: 24
            translationX: Math.max(0, Math.min(sk.w - 24, sk.frac * sk.w - 12))
        }
        attachedObjects: [
            LayoutUpdateHandler {
                onLayoutFrameChanged: sk.w = Math.max(1, layoutFrame.width)
            }
        ]
        onTouch: {
            var f = Math.max(0, Math.min(1, event.localX / sk.w));
            if (event.isDown() || event.isMove()) {
                sk.dragging = true;
                sk.dragFrac = f;
            } else if (event.isUp()) {
                player.seekFraction(f);
                sk.dragging = false;
            } else if (event.isCancel()) {
                sk.dragging = false;
            }
        }
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight
        }
        Label {
            text: player.positionText
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            textStyle.color: Color.create("#A79CC0")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 5
        }
        Label {
            text: player.durationText
            textStyle.color: Color.create("#A79CC0")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 5
        }
    }
}
