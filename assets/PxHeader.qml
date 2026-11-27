import bb.cascades 1.2

// Top bar of the pixel theme:  NGÀY dd/mm   ♥ VINYL ♥   GIỜ hh:mm AM
// With showBack the date block is replaced by a back button.
Container {
    id: hdr
    property bool showBack: false
    property string dateText: ""
    property string timeText: ""
    signal back()

    horizontalAlignment: HorizontalAlignment.Fill
    topPadding: 10
    leftPadding: 18
    rightPadding: 18

    function two(n) {
        return n < 10 ? "0" + n : "" + n;
    }
    function tick() {
        var d = new Date();
        var h = d.getHours();
        var h12 = h % 12;
        if (h12 == 0) h12 = 12;
        hdr.dateText = hdr.two(d.getDate()) + "/" + hdr.two(d.getMonth() + 1);
        hdr.timeText = hdr.two(h12) + ":" + hdr.two(d.getMinutes()) + (h < 12 ? "a" : "p");
    }
    onCreationCompleted: {
        hdr.tick();
        ticker.play();
    }

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        layout: DockLayout {}

        // left: back button or date
        Container {
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            IconButton {
                visible: hdr.showBack
                icon: "asset:///images/px/g_back.png"
                bgImage: "asset:///images/px/btn.amd"
                size: 68
                iconSize: 44
                onClicked: hdr.back()
            }
            Container {
                visible: !hdr.showBack
                ImageView {
                    imageSource: "asset:///images/px/lbl_date.png"
                }
                PxNumber {
                    text: hdr.dateText
                }
            }
        }

        ImageView {
            imageSource: "asset:///images/px/title.png"
            horizontalAlignment: HorizontalAlignment.Center
            verticalAlignment: VerticalAlignment.Center
        }

        // right: time
        Container {
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Center
            ImageView {
                imageSource: "asset:///images/px/lbl_time.png"
                horizontalAlignment: HorizontalAlignment.Right
            }
            PxNumber {
                text: hdr.timeText
                horizontalAlignment: HorizontalAlignment.Right
            }
        }
    }

    // dashed divider
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        topMargin: 8
        preferredHeight: 4
        background: dashPaint.imagePaint
    }

    // invisible node that drives the clock (Cascades QML has no Timer element)
    Container {
        preferredWidth: 1
        preferredHeight: 1
        opacity: 0
        animations: [
            TranslateTransition {
                id: ticker
                fromX: 0
                toX: 1
                duration: 5000
                onEnded: {
                    hdr.tick();
                    ticker.play();
                }
            }
        ]
    }

    attachedObjects: [
        ImagePaintDefinition {
            id: dashPaint
            imageSource: "asset:///images/px/dash.png"
            repeatPattern: RepeatPattern.X
        }
    ]
}
