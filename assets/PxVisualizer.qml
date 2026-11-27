import bb.cascades 1.2

// Pixel visualizer strip: 24 columns showing the real spectrum of the playing MP3/FLAC
// (player.spectrumNow(), computed by Spectrum.cpp); simulated while analysing or for other
// formats. Doubles as the seek bar: played columns are pink, touch/drag to seek.
Container {
    id: vis
    property variant levels: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4]
    property int maxH: 40
    property real w: 1
    property bool dragging: false
    property real dragFrac: 0
    property real frac: dragging ? dragFrac : player.progress
    property bool isPlaying: player.playing

    horizontalAlignment: HorizontalAlignment.Fill
    preferredHeight: vis.maxH
    minHeight: vis.maxH
    layout: StackLayout {
        orientation: LayoutOrientation.LeftToRight
    }

    function step() {
        var a = [];
        var prev = vis.levels;
        // real spectrum (MP3/FLAC, analysed in C++): falls back slowly for a smooth look
        if (player.spectrumReady) {
            var s = player.spectrumNow();
            for (var k = 0; k < 24; ++k) {
                var target = (player.playing && k < s.length) ? 4 + Math.round(s[k] / 255.0 * (vis.maxH - 4) / 4) * 4 : 4;
                a.push(Math.max(target, prev[k] - 8));
            }
            vis.levels = a;
            return;
        }
        var t = new Date().getTime() / 1000.0;
        for (var i = 0; i < 24; ++i) {
            if (!player.playing) {
                a.push(4);
                continue;
            }
            // slow travelling wave * random jitter, bass a bit taller on the left
            var env = 0.5 + 0.5 * Math.sin(t * 2.6 - i * 0.55);
            var bass = i < 6 ? 0.25 : 0.0;
            var v = 0.12 + (0.6 + bass) * env * (0.45 + 0.55 * Math.random());
            var h = Math.round(Math.min(1, v) * vis.maxH / 4) * 4;
            a.push(Math.max(4, h));
        }
        vis.levels = a;
    }
    onIsPlayingChanged: {
        vis.step();
        if (vis.isPlaying) driver.play();
    }
    onCreationCompleted: {
        vis.step();
        if (vis.isPlaying) driver.play();
    }

    attachedObjects: [
        LayoutUpdateHandler {
            onLayoutFrameChanged: vis.w = Math.max(1, layoutFrame.width)
        }
    ]
    onTouch: {
        var f = Math.max(0, Math.min(1, event.localX / vis.w));
        if (event.isDown() || event.isMove()) {
            vis.dragging = true;
            vis.dragFrac = f;
        } else if (event.isUp()) {
            player.seekFraction(f);
            vis.dragging = false;
        } else if (event.isCancel()) {
            vis.dragging = false;
        }
    }

    // invisible node that drives the animation (~12 frames per second)
    Container {
        preferredWidth: 0
        preferredHeight: 1
        opacity: 0
        animations: [
            TranslateTransition {
                id: driver
                fromX: 0
                toX: 1
                duration: 80
                onEnded: {
                    vis.step();
                    if (player.playing) driver.play();
                }
            }
        ]
    }

    VisBar {
        level: vis.levels[0]
        played: vis.frac * 24 > 0
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[1]
        played: vis.frac * 24 > 1
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[2]
        played: vis.frac * 24 > 2
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[3]
        played: vis.frac * 24 > 3
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[4]
        played: vis.frac * 24 > 4
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[5]
        played: vis.frac * 24 > 5
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[6]
        played: vis.frac * 24 > 6
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[7]
        played: vis.frac * 24 > 7
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[8]
        played: vis.frac * 24 > 8
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[9]
        played: vis.frac * 24 > 9
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[10]
        played: vis.frac * 24 > 10
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[11]
        played: vis.frac * 24 > 11
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[12]
        played: vis.frac * 24 > 12
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[13]
        played: vis.frac * 24 > 13
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[14]
        played: vis.frac * 24 > 14
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[15]
        played: vis.frac * 24 > 15
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[16]
        played: vis.frac * 24 > 16
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[17]
        played: vis.frac * 24 > 17
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[18]
        played: vis.frac * 24 > 18
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[19]
        played: vis.frac * 24 > 19
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[20]
        played: vis.frac * 24 > 20
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[21]
        played: vis.frac * 24 > 21
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[22]
        played: vis.frac * 24 > 22
    }
    VisBar {
        leftMargin: 4
        level: vis.levels[23]
        played: vis.frac * 24 > 23
    }
}