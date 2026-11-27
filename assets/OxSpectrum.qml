import bb.cascades 1.3

// Real-audio spectrum (24 bands from player.spectrumNow(), MP3/FLAC analysed in C++).
// Spec rule: never fake it. Formats that cannot be analysed show an "unavailable" note,
// and nothing is drawn while paused, hidden (active=false) or analysing.
Container {
    id: sp
    property bool mirrored: false
    property bool active: true
    property int maxH: 72
    property bool saver: player.setting("saver", false) == true || player.setting("saver", false) == "true"
    property variant levels: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property bool running: false

    horizontalAlignment: HorizontalAlignment.Fill
    preferredHeight: sp.maxH
    minHeight: sp.maxH
    layout: DockLayout {}

    function step() {
        var a = [];
        var prev = sp.levels;
        var s = (player.playing && player.spectrumReady) ? player.spectrumNow() : [];
        var any = false;
        var scale = sp.mirrored ? sp.maxH / 2 : sp.maxH;
        for (var k = 0; k < 24; ++k) {
            var target = k < s.length ? Math.round(s[k] / 255.0 * scale) : 0;
            var v = Math.max(target, prev[k] - (sp.mirrored ? 4 : 6));
            if (v < 0) v = 0;
            if (v > 0) any = true;
            a.push(v);
        }
        sp.levels = a;
        return any || (player.playing && player.spectrumReady);
    }
    function kick() {
        if (!sp.active) return;
        if (!sp.running) {
            sp.running = true;
            driver.play();
        }
    }
    property bool isPlaying: player.playing
    property bool ready: player.spectrumReady
    onIsPlayingChanged: sp.kick()
    onReadyChanged: sp.kick()
    onActiveChanged: sp.kick()
    onCreationCompleted: sp.kick()

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight
        }
        // drives the animation; invisible
        Container {
            preferredWidth: 0
            preferredHeight: 1
            opacity: 0
            animations: [
                TranslateTransition {
                    id: driver
                    fromX: 0
                    toX: 1
                    duration: sp.saver ? 150 : 66
                    onEnded: {
                        if (sp.active && sp.step()) driver.play();
                        else sp.running = false;
                    }
                }
            ]
        }
        OxBar {
            level: sp.levels[0]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[1]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[2]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[3]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[4]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[5]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[6]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[7]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[8]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[9]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[10]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[11]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[12]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[13]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[14]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[15]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[16]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[17]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[18]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[19]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[20]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[21]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[22]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
        OxBar {
            leftMargin: 5
            level: sp.levels[23]
            mirrored: sp.mirrored
            maxLevel: sp.mirrored ? sp.maxH / 2 : sp.maxH
        }
    }

    Label {
        visible: player.hasCurrent && (!player.spectrumSupported || !player.spectrumReady)
        text: !player.spectrumSupported ? "Phổ âm không khả dụng cho định dạng này" : "Đang phân tích phổ âm…"
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        textStyle.color: Color.create("#A79CC0")
        textStyle.fontSize: FontSize.PointValue
        textStyle.fontSizeValue: 5
    }
}