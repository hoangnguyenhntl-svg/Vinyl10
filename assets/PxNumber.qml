import bb.cascades 1.2

// Pixel-font number/clock: one ImageView per character (0-9 : / a=AM p=PM), up to 8 chars.
// prefix "d" = big digits (scale 3), "n" = small digits (scale 2).
Container {
    id: num
    property string text: ""
    property string prefix: "d"

    layout: StackLayout {
        orientation: LayoutOrientation.LeftToRight
    }

    function src(t, p, i) {
        if (i >= t.length) return "";
        var c = t.charAt(i);
        if (c == ":") return "asset:///images/px/d_col.png";
        if (c == "/") return "asset:///images/px/d_sl.png";
        if (c == "a") return "asset:///images/px/d_am.png";
        if (c == "p") return "asset:///images/px/d_pm.png";
        return "asset:///images/px/" + p + c + ".png";
    }

    ImageView {
        visible: num.text.length > 0
        imageSource: num.src(num.text, num.prefix, 0)
    }
    ImageView {
        visible: num.text.length > 1
        imageSource: num.src(num.text, num.prefix, 1)
    }
    ImageView {
        visible: num.text.length > 2
        imageSource: num.src(num.text, num.prefix, 2)
    }
    ImageView {
        visible: num.text.length > 3
        imageSource: num.src(num.text, num.prefix, 3)
    }
    ImageView {
        visible: num.text.length > 4
        imageSource: num.src(num.text, num.prefix, 4)
    }
    ImageView {
        visible: num.text.length > 5
        imageSource: num.src(num.text, num.prefix, 5)
    }
    ImageView {
        visible: num.text.length > 6
        imageSource: num.src(num.text, num.prefix, 6)
    }
    ImageView {
        visible: num.text.length > 7
        imageSource: num.src(num.text, num.prefix, 7)
    }
}
