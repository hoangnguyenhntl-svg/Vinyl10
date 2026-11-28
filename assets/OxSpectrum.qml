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
    property int gap: 9
    property bool circle: false
    property bool showNote: true
    property int ringR: Math.round(sp.maxH * 0.26)

    horizontalAlignment: HorizontalAlignment.Fill
    preferredHeight: sp.maxH
    minHeight: sp.maxH
    layout: DockLayout {}

    function step() {
        var a = [];
        var prev = sp.levels;
        var s = (player.playing && player.spectrumReady) ? player.spectrumNow() : [];
        var any = false;
        var scale = sp.circle ? Math.round(sp.maxH * 0.22) : (sp.mirrored ? sp.maxH / 2 : sp.maxH);
        for (var k = 0; k < 24; ++k) {
            var target = k < s.length ? Math.round(Math.pow(s[k] / 255.0, 1.7) * scale) : 0;
            var v = Math.max(target, prev[k] - (sp.mirrored ? 4 : 6));
            if (v < 0) v = 0;
            if (v > 0) any = true;
            a.push(v);
        }
        sp.levels = a;
        return any || (player.playing && player.spectrumReady);
    }
    // particles: glowing dots per band instead of bars (Visualize "Particles" mode)
    property bool particles: false
    // battery: no animation while minimised / screen off (player.foreground)
    property bool live: sp.active && player.foreground
    function kick() {
        if (!sp.live) return;
        if (!sp.running) {
            sp.running = true;
            driver.play();
        }
    }
    property bool isPlaying: player.playing
    property bool ready: player.spectrumReady
    onIsPlayingChanged: sp.kick()
    onReadyChanged: sp.kick()
    onLiveChanged: sp.kick()
    onCreationCompleted: sp.kick()

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        opacity: sp.circle || sp.particles ? 0.0 : 1.0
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
                        if (sp.live && sp.step()) driver.play();
                        else sp.running = false;
                    }
                }
            ]
        }
        OxBar {
            level: sp.levels[0]
            index: 0
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[1]
            index: 1
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[2]
            index: 2
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[3]
            index: 3
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[4]
            index: 4
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[5]
            index: 5
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[6]
            index: 6
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[7]
            index: 7
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[8]
            index: 8
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[9]
            index: 9
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[10]
            index: 10
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[11]
            index: 11
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[12]
            index: 12
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[13]
            index: 13
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[14]
            index: 14
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[15]
            index: 15
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[16]
            index: 16
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[17]
            index: 17
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[18]
            index: 18
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[19]
            index: 19
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[20]
            index: 20
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[21]
            index: 21
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[22]
            index: 22
            mirrored: sp.mirrored
        }
        OxBar {
            leftMargin: sp.gap
            level: sp.levels[23]
            index: 23
            mirrored: sp.mirrored
        }
    }

    Label {
        visible: sp.showNote && player.hasCurrent && (!player.spectrumSupported || !player.spectrumReady)
        text: !player.spectrumSupported ? "Phổ âm không khả dụng cho định dạng này" : "Đang phân tích phổ âm…"
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        textStyle.color: Color.create("#A79CC0")
        textStyle.fontSize: FontSize.PointValue
        textStyle.fontSizeValue: 5
    }
    // Circle mode: 48 radial bars, left half mirrors the right half (bass at the top)
    ControlDelegate {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        delegateActive: sp.circle
        sourceComponent: ComponentDefinition {
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                layout: DockLayout {}
                OxCircleBar {
                    level: sp.levels[0]
                    angle: 0
                    radius: sp.ringR
                    color: "#8B5CF6"
                }
                OxCircleBar {
                    level: sp.levels[1]
                    angle: 7.5
                    radius: sp.ringR
                    color: "#8661F6"
                }
                OxCircleBar {
                    level: sp.levels[2]
                    angle: 15
                    radius: sp.ringR
                    color: "#8266F5"
                }
                OxCircleBar {
                    level: sp.levels[3]
                    angle: 22.5
                    radius: sp.ringR
                    color: "#7D6CF5"
                }
                OxCircleBar {
                    level: sp.levels[4]
                    angle: 30
                    radius: sp.ringR
                    color: "#7971F5"
                }
                OxCircleBar {
                    level: sp.levels[5]
                    angle: 37.5
                    radius: sp.ringR
                    color: "#7476F4"
                }
                OxCircleBar {
                    level: sp.levels[6]
                    angle: 45
                    radius: sp.ringR
                    color: "#707BF4"
                }
                OxCircleBar {
                    level: sp.levels[7]
                    angle: 52.5
                    radius: sp.ringR
                    color: "#6B80F4"
                }
                OxCircleBar {
                    level: sp.levels[8]
                    angle: 60
                    radius: sp.ringR
                    color: "#6685F3"
                }
                OxCircleBar {
                    level: sp.levels[9]
                    angle: 67.5
                    radius: sp.ringR
                    color: "#628BF3"
                }
                OxCircleBar {
                    level: sp.levels[10]
                    angle: 75
                    radius: sp.ringR
                    color: "#5D90F3"
                }
                OxCircleBar {
                    level: sp.levels[11]
                    angle: 82.5
                    radius: sp.ringR
                    color: "#5995F2"
                }
                OxCircleBar {
                    level: sp.levels[12]
                    angle: 90
                    radius: sp.ringR
                    color: "#549AF2"
                }
                OxCircleBar {
                    level: sp.levels[13]
                    angle: 97.5
                    radius: sp.ringR
                    color: "#509FF1"
                }
                OxCircleBar {
                    level: sp.levels[14]
                    angle: 105
                    radius: sp.ringR
                    color: "#4BA4F1"
                }
                OxCircleBar {
                    level: sp.levels[15]
                    angle: 112.5
                    radius: sp.ringR
                    color: "#47AAF1"
                }
                OxCircleBar {
                    level: sp.levels[16]
                    angle: 120
                    radius: sp.ringR
                    color: "#42AFF0"
                }
                OxCircleBar {
                    level: sp.levels[17]
                    angle: 127.5
                    radius: sp.ringR
                    color: "#3DB4F0"
                }
                OxCircleBar {
                    level: sp.levels[18]
                    angle: 135
                    radius: sp.ringR
                    color: "#39B9F0"
                }
                OxCircleBar {
                    level: sp.levels[19]
                    angle: 142.5
                    radius: sp.ringR
                    color: "#34BEEF"
                }
                OxCircleBar {
                    level: sp.levels[20]
                    angle: 150
                    radius: sp.ringR
                    color: "#30C3EF"
                }
                OxCircleBar {
                    level: sp.levels[21]
                    angle: 157.5
                    radius: sp.ringR
                    color: "#2BC9EF"
                }
                OxCircleBar {
                    level: sp.levels[22]
                    angle: 165
                    radius: sp.ringR
                    color: "#27CEEE"
                }
                OxCircleBar {
                    level: sp.levels[23]
                    angle: 172.5
                    radius: sp.ringR
                    color: "#22D3EE"
                }
                OxCircleBar {
                    level: sp.levels[23]
                    angle: 180
                    radius: sp.ringR
                    color: "#E040FB"
                }
                OxCircleBar {
                    level: sp.levels[22]
                    angle: 187.5
                    radius: sp.ringR
                    color: "#DC41FB"
                }
                OxCircleBar {
                    level: sp.levels[21]
                    angle: 195
                    radius: sp.ringR
                    color: "#D942FB"
                }
                OxCircleBar {
                    level: sp.levels[20]
                    angle: 202.5
                    radius: sp.ringR
                    color: "#D544FA"
                }
                OxCircleBar {
                    level: sp.levels[19]
                    angle: 210
                    radius: sp.ringR
                    color: "#D145FA"
                }
                OxCircleBar {
                    level: sp.levels[18]
                    angle: 217.5
                    radius: sp.ringR
                    color: "#CE46FA"
                }
                OxCircleBar {
                    level: sp.levels[17]
                    angle: 225
                    radius: sp.ringR
                    color: "#CA47FA"
                }
                OxCircleBar {
                    level: sp.levels[16]
                    angle: 232.5
                    radius: sp.ringR
                    color: "#C649F9"
                }
                OxCircleBar {
                    level: sp.levels[15]
                    angle: 240
                    radius: sp.ringR
                    color: "#C24AF9"
                }
                OxCircleBar {
                    level: sp.levels[14]
                    angle: 247.5
                    radius: sp.ringR
                    color: "#BF4BF9"
                }
                OxCircleBar {
                    level: sp.levels[13]
                    angle: 255
                    radius: sp.ringR
                    color: "#BB4CF9"
                }
                OxCircleBar {
                    level: sp.levels[12]
                    angle: 262.5
                    radius: sp.ringR
                    color: "#B74DF9"
                }
                OxCircleBar {
                    level: sp.levels[11]
                    angle: 270
                    radius: sp.ringR
                    color: "#B44FF8"
                }
                OxCircleBar {
                    level: sp.levels[10]
                    angle: 277.5
                    radius: sp.ringR
                    color: "#B050F8"
                }
                OxCircleBar {
                    level: sp.levels[9]
                    angle: 285
                    radius: sp.ringR
                    color: "#AC51F8"
                }
                OxCircleBar {
                    level: sp.levels[8]
                    angle: 292.5
                    radius: sp.ringR
                    color: "#A952F8"
                }
                OxCircleBar {
                    level: sp.levels[7]
                    angle: 300
                    radius: sp.ringR
                    color: "#A553F8"
                }
                OxCircleBar {
                    level: sp.levels[6]
                    angle: 307.5
                    radius: sp.ringR
                    color: "#A155F7"
                }
                OxCircleBar {
                    level: sp.levels[5]
                    angle: 315
                    radius: sp.ringR
                    color: "#9D56F7"
                }
                OxCircleBar {
                    level: sp.levels[4]
                    angle: 322.5
                    radius: sp.ringR
                    color: "#9A57F7"
                }
                OxCircleBar {
                    level: sp.levels[3]
                    angle: 330
                    radius: sp.ringR
                    color: "#9658F7"
                }
                OxCircleBar {
                    level: sp.levels[2]
                    angle: 337.5
                    radius: sp.ringR
                    color: "#925AF6"
                }
                OxCircleBar {
                    level: sp.levels[1]
                    angle: 345
                    radius: sp.ringR
                    color: "#8F5BF6"
                }
                OxCircleBar {
                    level: sp.levels[0]
                    angle: 352.5
                    radius: sp.ringR
                    color: "#8B5CF6"
                }
            }
        }
    }
    // Particles mode: 24 rays of dots bursting from the centre (bass at the top, the left half
    // mirrors the right; magenta on the left, cyan on the right, like the viz_t3 art).
    // Loaded only in that mode, so its image views stay out of memory elsewhere.
    ControlDelegate {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        delegateActive: sp.particles
        sourceComponent: ComponentDefinition {
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                layout: DockLayout {}
                ImageView {
                    imageSource: "asset:///images/onyx/dot.png"
                    filterColor: Color.create("#C4B5FD")
                    preferredWidth: 18
                    preferredHeight: 18
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                    opacity: player.playing ? 1.0 : 0.4
                }
                OxParticle {
                    level: Math.round(sp.levels[0] * 0.37)
                    angle: 0
                    color: "#8B5CF6"
                }
                OxParticle {
                    level: Math.round(sp.levels[2] * 0.37)
                    angle: 15
                    color: "#707BF4"
                }
                OxParticle {
                    level: Math.round(sp.levels[4] * 0.37)
                    angle: 30
                    color: "#5698F2"
                }
                OxParticle {
                    level: Math.round(sp.levels[6] * 0.37)
                    angle: 45
                    color: "#41B0F0"
                }
                OxParticle {
                    level: Math.round(sp.levels[8] * 0.37)
                    angle: 60
                    color: "#30C3EF"
                }
                OxParticle {
                    level: Math.round(sp.levels[10] * 0.37)
                    angle: 75
                    color: "#26CFEE"
                }
                OxParticle {
                    level: Math.round(sp.levels[12] * 0.37)
                    angle: 90
                    color: "#22D3EE"
                }
                OxParticle {
                    level: Math.round(sp.levels[13] * 0.37)
                    angle: 105
                    color: "#26CFEE"
                }
                OxParticle {
                    level: Math.round(sp.levels[15] * 0.37)
                    angle: 120
                    color: "#30C3EF"
                }
                OxParticle {
                    level: Math.round(sp.levels[17] * 0.37)
                    angle: 135
                    color: "#41B0F0"
                }
                OxParticle {
                    level: Math.round(sp.levels[19] * 0.37)
                    angle: 150
                    color: "#5698F2"
                }
                OxParticle {
                    level: Math.round(sp.levels[21] * 0.37)
                    angle: 165
                    color: "#707BF4"
                }
                OxParticle {
                    level: Math.round(sp.levels[23] * 0.37)
                    angle: 180
                    color: "#8B5CF6"
                }
                OxParticle {
                    level: Math.round(sp.levels[21] * 0.37)
                    angle: 195
                    color: "#A155F7"
                }
                OxParticle {
                    level: Math.round(sp.levels[19] * 0.37)
                    angle: 210
                    color: "#B64EF8"
                }
                OxParticle {
                    level: Math.round(sp.levels[17] * 0.37)
                    angle: 225
                    color: "#C748FA"
                }
                OxParticle {
                    level: Math.round(sp.levels[15] * 0.37)
                    angle: 240
                    color: "#D544FA"
                }
                OxParticle {
                    level: Math.round(sp.levels[13] * 0.37)
                    angle: 255
                    color: "#DD41FB"
                }
                OxParticle {
                    level: Math.round(sp.levels[12] * 0.37)
                    angle: 270
                    color: "#E040FB"
                }
                OxParticle {
                    level: Math.round(sp.levels[10] * 0.37)
                    angle: 285
                    color: "#DD41FB"
                }
                OxParticle {
                    level: Math.round(sp.levels[8] * 0.37)
                    angle: 300
                    color: "#D544FA"
                }
                OxParticle {
                    level: Math.round(sp.levels[6] * 0.37)
                    angle: 315
                    color: "#C748FA"
                }
                OxParticle {
                    level: Math.round(sp.levels[4] * 0.37)
                    angle: 330
                    color: "#B64EF8"
                }
                OxParticle {
                    level: Math.round(sp.levels[2] * 0.37)
                    angle: 345
                    color: "#A155F7"
                }
            }
        }
    }
}
