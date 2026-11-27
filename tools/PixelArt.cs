// Pixel-art asset generator for the "Pixel Pet" theme of Vinyl (BB10).
// Compiled and run by tools/make_pixel_assets.ps1 (Windows PowerShell, no Python needed).
// Everything is drawn on a small "grid" canvas and scaled up with nearest-neighbour.
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.Collections.Generic;

public delegate bool Mask(double x, double y);

public class Cv
{
    public int W, H;
    public Color[,] Px;

    public Cv(int w, int h)
    {
        W = w; H = h; Px = new Color[w, h];
        for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) Px[x, y] = Color.Transparent;
    }

    public void Set(int x, int y, Color c) { if (x >= 0 && y >= 0 && x < W && y < H && c.A > 0) Px[x, y] = c; }
    public bool Opaque(int x, int y) { return x >= 0 && y >= 0 && x < W && y < H && Px[x, y].A > 0; }
    public void Rect(int x, int y, int w, int h, Color c) { for (int i = x; i < x + w; i++) for (int j = y; j < y + h; j++) Set(i, j, c); }

    bool[,] Eval(Mask m)
    {
        bool[,] r = new bool[W, H];
        for (int x = 0; x < W; x++) for (int y = 0; y < H; y++) r[x, y] = m(x + 0.5, y + 0.5);
        return r;
    }
    static bool In(bool[,] m, int x, int y, int w, int h) { return x >= 0 && y >= 0 && x < w && y < h && m[x, y]; }

    // fill the mask; edge pixels (inside) get the outline colour
    public void Shape(Mask mask, Color fill, Color outline)
    {
        bool[,] m = Eval(mask);
        for (int x = 0; x < W; x++) for (int y = 0; y < H; y++)
        {
            if (!m[x, y]) continue;
            bool edge = !(In(m, x - 1, y, W, H) && In(m, x + 1, y, W, H) && In(m, x, y - 1, W, H) && In(m, x, y + 1, W, H));
            Set(x, y, edge && outline.A > 0 ? outline : fill);
        }
    }
    // fill the mask, then draw an outline *around* it (good for thin strokes)
    public void ShapeO(Mask mask, Color fill, Color outline)
    {
        bool[,] m = Eval(mask);
        for (int x = 0; x < W; x++) for (int y = 0; y < H; y++)
        {
            if (m[x, y]) { Set(x, y, fill); continue; }
            if (outline.A == 0) continue;
            if (In(m, x - 1, y, W, H) || In(m, x + 1, y, W, H) || In(m, x, y - 1, W, H) || In(m, x, y + 1, W, H)) Set(x, y, outline);
        }
    }
    public void Blit(Cv o, int ox, int oy)
    {
        for (int x = 0; x < o.W; x++) for (int y = 0; y < o.H; y++) Set(ox + x, oy + y, o.Px[x, y]);
    }
    public void Sprite(string[] rows, Dictionary<char, Color> pal, int ox, int oy)
    {
        for (int y = 0; y < rows.Length; y++)
            for (int x = 0; x < rows[y].Length; x++)
            {
                Color c;
                if (pal.TryGetValue(rows[y][x], out c)) Set(ox + x, oy + y, c);
            }
    }
    public Bitmap ToBitmap(int s)
    {
        Bitmap b = new Bitmap(W * s, H * s, PixelFormat.Format32bppArgb);
        for (int x = 0; x < W; x++) for (int y = 0; y < H; y++)
        {
            Color c = Px[x, y];
            if (c.A == 0) continue;
            for (int i = 0; i < s; i++) for (int j = 0; j < s; j++) b.SetPixel(x * s + i, y * s + j, c);
        }
        return b;
    }
    public void Save(string path, int s)
    {
        using (Bitmap b = ToBitmap(s)) b.Save(path, ImageFormat.Png);
    }
}

public static class PA
{
    public static Color C(string hex) { return ColorTranslator.FromHtml(hex); }

    // ---- palette (sampled from the reference look) ----
    public static Color CR = C("#EFF1C9");   // cream screen
    public static Color CG = C("#E3E6B9");   // LCD grid line
    public static Color PN = C("#F7F8DF");   // panel fill
    public static Color IN = C("#3B2E52");   // ink
    public static Color IS = C("#7A6C93");   // soft ink
    public static Color OL = C("#5E4E74");   // object outline
    public static Color PK = C("#F29BB5");   // pink
    public static Color PD = C("#D7678D");   // dark pink
    public static Color PL = C("#F9D3DE");   // light pink
    public static Color LV = C("#CDB9E0");   // lavender
    public static Color LD = C("#9E88BF");   // dark lavender
    public static Color LL = C("#E8DEF1");   // light lavender
    public static Color MT = C("#B3D6A4");   // mint
    public static Color MD = C("#7EAD87");   // dark mint
    public static Color MK = C("#557F62");   // deep green
    public static Color WH = C("#FCFCF0");   // white
    public static Color VN = C("#2E2540");   // vinyl black
    public static Color VG = C("#4E416A");   // vinyl groove
    public static Color NONE = Color.Transparent;

    // ---- masks ----
    public static Mask Circle(double cx, double cy, double r) { return delegate(double x, double y) { return (x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r; }; }
    public static Mask Ellipse(double cx, double cy, double rx, double ry) { return delegate(double x, double y) { double a = (x - cx) / rx, b = (y - cy) / ry; return a * a + b * b <= 1; }; }
    public static Mask Ring(double cx, double cy, double r0, double r1) { return delegate(double x, double y) { double d = (x - cx) * (x - cx) + (y - cy) * (y - cy); return d >= r0 * r0 && d <= r1 * r1; }; }
    public static Mask Box(double x0, double y0, double w, double h) { return delegate(double x, double y) { return x >= x0 && x <= x0 + w && y >= y0 && y <= y0 + h; }; }
    public static Mask Seg(double ax, double ay, double bx, double by, double t)
    {
        return delegate(double x, double y)
        {
            double dx = bx - ax, dy = by - ay, l = dx * dx + dy * dy;
            double u = l == 0 ? 0 : Math.Max(0, Math.Min(1, ((x - ax) * dx + (y - ay) * dy) / l));
            double px = ax + u * dx - x, py = ay + u * dy - y;
            return px * px + py * py <= t * t / 4;
        };
    }
    public static Mask Poly(params double[] p)
    {
        return delegate(double x, double y)
        {
            bool c = false; int n = p.Length / 2;
            for (int i = 0, j = n - 1; i < n; j = i++)
            {
                double xi = p[2 * i], yi = p[2 * i + 1], xj = p[2 * j], yj = p[2 * j + 1];
                if (((yi > y) != (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi)) c = !c;
            }
            return c;
        };
    }
    public static Mask Heart(double cx, double cy, double s)
    {
        return delegate(double x, double y)
        {
            double X = (x - cx) / s, Y = -(y - cy) / s;
            double a = X * X + Y * Y - 1;
            return a * a * a - X * X * Y * Y * Y <= 0;
        };
    }
    public static Mask Or(params Mask[] ms) { return delegate(double x, double y) { foreach (Mask m in ms) if (m(x, y)) return true; return false; }; }
    public static Mask And(Mask a, Mask b) { return delegate(double x, double y) { return a(x, y) && b(x, y); }; }
    public static Mask Not(Mask a) { return delegate(double x, double y) { return !a(x, y); }; }

    // rounded rectangle with "stepped" pixel corners
    public static Mask RRect(double x0, double y0, double w, double h, double r)
    {
        return delegate(double x, double y)
        {
            if (x < x0 || y < y0 || x > x0 + w || y > y0 + h) return false;
            double cx = Math.Max(x0 + r, Math.Min(x0 + w - r, x));
            double cy = Math.Max(y0 + r, Math.Min(y0 + h - r, y));
            return (x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r + 0.01;
        };
    }

    // ---- 1-bit text (non-antialiased system font = crisp pixel glyphs, Vietnamese included) ----
    public static Cv Text(string s, string font, float size, bool bold, Color col, int padTop, int padBot)
    {
        using (Bitmap b = new Bitmap(600, 60))
        using (Graphics g = Graphics.FromImage(b))
        using (Font f = new Font(font, size, bold ? FontStyle.Bold : FontStyle.Regular, GraphicsUnit.Pixel))
        {
            g.Clear(Color.Transparent);
            g.TextRenderingHint = TextRenderingHint.SingleBitPerPixelGridFit;
            g.DrawString(s, f, Brushes.Black, 2, 10, StringFormat.GenericTypographic);
            int minX = 9999, maxX = -1, minY = 9999, maxY = -1;
            for (int x = 0; x < b.Width; x++) for (int y = 0; y < b.Height; y++)
                if (b.GetPixel(x, y).A > 128) { minX = Math.Min(minX, x); maxX = Math.Max(maxX, x); minY = Math.Min(minY, y); maxY = Math.Max(maxY, y); }
            if (maxX < 0) return new Cv(1, 1);
            // fixed vertical box (baseline aligned) when padTop/padBot >= 0
            int top = padTop >= 0 ? 10 + padTop : minY;
            int bot = padBot >= 0 ? 10 + padBot : maxY;
            if (padTop >= 0 && minY < top) top = minY;
            Cv c = new Cv(maxX - minX + 1, bot - top + 1);
            for (int x = minX; x <= maxX; x++) for (int y = top; y <= bot; y++)
                if (y >= 0 && y < b.Height && b.GetPixel(x, y).A > 128) c.Set(x - minX, y - top, col);
            return c;
        }
    }

    public static void Amd(string dir, string name, string png, int l, int t, int r, int b)
    {
        File.WriteAllText(Path.Combine(dir, name),
            "#RimCascadesAssetMetaData version=1.0\nsource: \"" + png + "\"\nnineSliceMarginLeft: " + l + "\nnineSliceMarginTop: " + t + "\nnineSliceMarginRight: " + r + "\nnineSliceMarginBottom: " + b + "\n");
    }

    static Dictionary<char, Color> Pal(params object[] kv)
    {
        Dictionary<char, Color> d = new Dictionary<char, Color>();
        for (int i = 0; i < kv.Length; i += 2) d[(char)kv[i]] = (Color)kv[i + 1];
        return d;
    }

    public static readonly string[] SmallHeart = {
        ".OOO.OOO.",
        "OPPPOPPPO",
        "OPWPPPPPO",
        "OPPPPPPPO",
        ".OPPPPPO.",
        "..OPPPO..",
        "...OPO...",
        "....O....",
    };

    public static Cv HeartSprite(bool on)
    {
        Cv c = new Cv(9, 8);
        if (on) c.Sprite(SmallHeart, Pal('O', PD, 'P', PK, 'W', WH), 0, 0);
        else c.Sprite(SmallHeart, Pal('O', IN), 0, 0);
        return c;
    }

    // ================================================================
    public static void Run(string outDir, string iconPath)
    {
        Directory.CreateDirectory(outDir);
        string d = outDir;

        // ---- LCD grid tile (power-of-two for ImagePaint tiling) ----
        Cv grid = new Cv(4, 4); grid.Rect(0, 0, 4, 4, CR); grid.Rect(3, 0, 1, 4, CG); grid.Rect(0, 3, 4, 1, CG);
        grid.Save(Path.Combine(d, "grid.png"), 1);
        Cv dash = new Cv(8, 2); dash.Rect(0, 0, 4, 2, IS);
        dash.Save(Path.Combine(d, "dash.png"), 2);           // 16x4

        // ---- hearts ----
        HeartSprite(true).Save(Path.Combine(d, "heart_on.png"), 4);
        HeartSprite(false).Save(Path.Combine(d, "heart_off.png"), 4);
        HeartSprite(true).Save(Path.Combine(d, "heart_s.png"), 3);

        // ---- title  ♥ VINYL ♥ ----
        Cv word = Text("VINYL", "Verdana", 13, true, IN, -1, -1);
        Cv title = new Cv(9 + 5 + word.W + 5 + 9, Math.Max(9, word.H));
        title.Blit(HeartSprite(false), 0, (title.H - 8) / 2);
        title.Blit(word, 14, (title.H - word.H) / 2);
        title.Blit(HeartSprite(false), 14 + word.W + 5, (title.H - 8) / 2);
        title.Save(Path.Combine(d, "title.png"), 3);

        // ---- pixel labels (scale 3) ----
        string[][] labels3 = {
            new string[] { "lbl_prog", "TIẾN ĐỘ" }, new string[] { "lbl_queue", "HÀNG ĐỢI" },
            new string[] { "lbl_love", "YÊU THÍCH" }, new string[] { "lbl_track", "BÀI" },
            new string[] { "lbl_lib", "KHO" }, new string[] { "lbl_now", "ĐANG NGHE:" },
            new string[] { "lbl_empty", "CHƯA CÓ NHẠC" }, new string[] { "lbl_scan", "ĐANG QUÉT…" },
        };
        foreach (string[] l in labels3) Text(l[1], "Verdana", 11, false, IN, 0, 13).Save(Path.Combine(d, l[0] + ".png"), 3);
        // smaller labels (scale 2) for home stats line
        string[][] labels2 = {
            new string[] { "lbl_date", "NGÀY" }, new string[] { "lbl_time", "GIỜ" },
            new string[] { "s_album", "ALBUM" }, new string[] { "s_artist", "NGHỆ SĨ" }, new string[] { "s_song", "BÀI HÁT" },
        };
        foreach (string[] l in labels2) Text(l[1], "Verdana", 11, false, IS, 0, 13).Save(Path.Combine(d, l[0] + ".png"), 2);

        // stat labels at scale 2 (now-playing stats band)
        string[][] labelsS = {
            new string[] { "lbl2_prog", "TIẾN ĐỘ" }, new string[] { "lbl2_queue", "HÀNG ĐỢI" },
            new string[] { "lbl2_love", "YÊU THÍCH" }, new string[] { "lbl2_track", "BÀI" },
            new string[] { "lbl2_lib", "KHO" }, new string[] { "lbl2_now", "ĐANG NGHE:" },
        };
        foreach (string[] l in labelsS) Text(l[1], "Verdana", 11, false, IN, 0, 13).Save(Path.Combine(d, l[0] + ".png"), 2);
        // ---- pixel digits: d0-d9, d_col, d_sl, d_am, d_pm (scale 3) and n0-n9 (scale 2) ----
        string chars = "0123456789";
        for (int i = 0; i < chars.Length; i++)
        {
            Cv g3 = Text(chars.Substring(i, 1), "Verdana", 11, true, IN, 0, 13);
            Cv cell = new Cv(9, g3.H); cell.Blit(g3, (9 - g3.W) / 2, 0); cell.Save(Path.Combine(d, "d" + chars[i] + ".png"), 3);
            Cv g2 = Text(chars.Substring(i, 1), "Verdana", 11, true, IN, 0, 13);
            Cv cell2 = new Cv(9, g2.H); cell2.Blit(g2, (9 - g2.W) / 2, 0); cell2.Save(Path.Combine(d, "n" + chars[i] + ".png"), 2);
        }
        Cv col = Text(":", "Verdana", 11, true, IN, 0, 13); Cv colc = new Cv(col.W + 2, col.H); colc.Blit(col, 1, 0); colc.Save(Path.Combine(d, "d_col.png"), 3);
        Text("/", "Verdana", 11, true, IN, 0, 13).Save(Path.Combine(d, "d_sl.png"), 3);
        Cv am = Text("AM", "Verdana", 11, true, IN, 0, 13); Cv amc = new Cv(am.W + 4, am.H); amc.Blit(am, 4, 0); amc.Save(Path.Combine(d, "d_am.png"), 3);
        Cv pm = Text("PM", "Verdana", 11, true, IN, 0, 13); Cv pmc = new Cv(pm.W + 4, pm.H); pmc.Blit(pm, 4, 0); pmc.Save(Path.Combine(d, "d_pm.png"), 3);

        // ---- battery 0..3 ----
        for (int n = 0; n <= 3; n++)
        {
            Cv b = new Cv(23, 11);
            b.Shape(RRect(0, 0, 20, 11, 1.2), NONE, IN);
            b.Rect(1, 1, 18, 9, PN);
            b.Rect(20, 3, 3, 5, IN);
            for (int k = 0; k < 3; k++) b.Rect(3 + k * 5, 3, 4, 5, k < n ? PK : LL);
            b.Save(Path.Combine(d, "battery" + n + ".png"), 4);
            b.Save(Path.Combine(d, "battery_s" + n + ".png"), 3);
        }

        // ---- sparkles ----
        Color[] sc = { PK, LD, MD };
        string[] sn = { "spark_pink", "spark_lav", "spark_mint" };
        for (int i = 0; i < 3; i++)
        {
            Cv s = new Cv(9, 9);
            s.Rect(4, 0, 1, 9, sc[i]); s.Rect(0, 4, 9, 1, sc[i]);
            s.Rect(3, 3, 3, 3, sc[i]); s.Set(4, 4, WH);
            s.Save(Path.Combine(d, sn[i] + ".png"), 4);
        }

        // ---- 9-slice boxes ----
        Box9(d, "tile", 12, 2.4, PN, LD, 4);
        Box9(d, "tile_sel", 12, 2.4, PL, PD, 4);
        Box9(d, "pill", 16, 4.6, WH, OL, 3);
        Box9(d, "btn", 12, 2.4, WH, OL, 4);
        Box9(d, "row_sel", 12, 2.4, PL, NONE, 4);
        PanelPiece(d, "panel", true, true);
        PanelPiece(d, "panel_top", true, false);
        PanelPiece(d, "panel_mid", false, false);
        PanelPiece(d, "panel_bot", false, true);
        PanelPiece(d, "panel_single", true, true);

        // ---- icons (16x16, scale 3) ----
        Icons(d);

        // ---- vinyl disc ----
        Vinyl().Save(Path.Combine(d, "vinyl.png"), 5);

        // ---- room scene ----
        Scene().Save(Path.Combine(d, "scene.png"), 4);

        // ---- placeholders ----
        NoCover(60).Save(Path.Combine(d, "nocover.png"), 4);
        NoCover(28).Save(Path.Combine(d, "nocover_t.png"), 2);

        // ---- app icon 114x114 ----
        if (iconPath != null) AppIcon().Save(iconPath, 3);
    }

    static void Box9(string d, string name, int n, double r, Color fill, Color border, int s)
    {
        Cv c = new Cv(n, n);
        c.Shape(RRect(0, 0, n, n, r), fill, border);
        c.Save(Path.Combine(d, name + ".png"), s);
        int m = (int)Math.Ceiling(r + 1) * s;
        Amd(d, name + ".amd", name + ".png", m, m, m, m);
    }

    // list panel pieces: rounded top/bottom on demand, side borders always
    static void PanelPiece(string d, string name, bool top, bool bot)
    {
        int n = 12, s = 4; double r = 2.4;
        Cv c = new Cv(n, n);
        double y0 = top ? 0 : -6, h = n + (top ? 0 : 6) + (bot ? 0 : 6);
        c.Shape(RRect(0, y0, n, h, r), PN, OL);
        c.Save(Path.Combine(d, name + ".png"), s);
        int m = (int)Math.Ceiling(r + 1) * s;
        Amd(d, name + ".amd", name + ".png", m, top ? m : 4, m, bot ? m : 4);
    }

    static Cv NewIcon() { return new Cv(16, 16); }

    static void Icons(string d)
    {
        int S = 3;
        Cv c;

        // album: small record
        c = NewIcon();
        c.Shape(Circle(8, 8, 7.2), VN, VN);
        c.Shape(Ring(8, 8, 4.6, 5.4), VG, NONE);
        c.Shape(Circle(8, 8, 2.8), PK, PD);
        c.Set(7, 7, WH); c.Set(8, 8, WH);
        c.Set(4, 4, LV); c.Set(5, 3, LV);
        c.Save(Path.Combine(d, "i_album.png"), S);

        // artist: microphone
        c = NewIcon();
        c.ShapeO(Seg(8, 9, 8, 13.5, 2.2), IN, NONE);
        c.ShapeO(Seg(4.5, 14.5, 11.5, 14.5, 1.6), IN, NONE);
        c.Shape(Circle(8, 5.2, 4.3), LV, OL);
        c.Set(6, 4, LL); c.Set(7, 3, LL);
        c.Set(7, 6, LD); c.Set(9, 6, LD); c.Set(8, 5, LD); c.Set(10, 4, LD);
        c.Save(Path.Combine(d, "i_artist.png"), S);

        // song: double note
        c = NewIcon();
        c.ShapeO(Or(Seg(6.2, 4.5, 6.2, 12, 1.3), Seg(12.8, 2.8, 12.8, 10.5, 1.3), Seg(6.2, 4.2, 12.8, 2.6, 2.6)), IN, NONE);
        c.Shape(Ellipse(4.4, 12.4, 2.6, 2.1), PK, OL);
        c.Shape(Ellipse(11, 10.8, 2.6, 2.1), PK, OL);
        c.Save(Path.Combine(d, "i_song.png"), S);

        // favourites: big heart
        c = NewIcon();
        c.Shape(Heart(8, 8.3, 6.6), PK, PD);
        c.Set(4, 5, WH); c.Set(5, 4, WH);
        c.Save(Path.Combine(d, "i_fav.png"), S);
        c.Save(Path.Combine(d, "i_heart_on.png"), S);
        c = NewIcon();
        c.Shape(Heart(8, 8.3, 6.6), NONE, IN);
        c.Save(Path.Combine(d, "i_heart_off.png"), S);

        // now playing: headphones
        c = NewIcon();
        c.ShapeO(And(Ring(8, 9, 5.4, 6.8), Box(0, 0, 16, 9.5)), IN, NONE);
        c.Shape(RRect(1.5, 8, 4, 6.5, 1.2), PK, OL);
        c.Shape(RRect(10.5, 8, 4, 6.5, 1.2), PK, OL);
        c.Save(Path.Combine(d, "i_now.png"), S);

        // play / pause
        c = NewIcon();
        c.Shape(Poly(3.5, 1.5, 14.5, 8, 3.5, 14.5), PK, OL);
        c.Set(5, 5, WH); c.Set(5, 6, WH);
        c.Save(Path.Combine(d, "i_play.png"), S);
        c = NewIcon();
        c.Shape(RRect(2.5, 2, 4.5, 12, 0.8), PK, OL);
        c.Shape(RRect(9, 2, 4.5, 12, 0.8), PK, OL);
        c.Save(Path.Combine(d, "i_pause.png"), S);

        // next / prev
        c = NewIcon();
        c.Shape(Poly(1.5, 2.5, 10.5, 8, 1.5, 13.5), LV, OL);
        c.Shape(RRect(10.5, 2.5, 3.5, 11, 0.6), LV, OL);
        c.Save(Path.Combine(d, "i_next.png"), S);
        c = NewIcon();
        c.Shape(Poly(14.5, 2.5, 5.5, 8, 14.5, 13.5), LV, OL);
        c.Shape(RRect(2, 2.5, 3.5, 11, 0.6), LV, OL);
        c.Save(Path.Combine(d, "i_prev.png"), S);

        // shuffle
        c = NewIcon();
        c.ShapeO(Or(Seg(1.5, 4.5, 5, 4.5, 2), Seg(5, 4.5, 10, 11.5, 2), Seg(10, 11.5, 12, 11.5, 2),
                    Seg(1.5, 11.5, 5, 11.5, 2), Seg(5, 11.5, 10, 4.5, 2), Seg(10, 4.5, 12, 4.5, 2),
                    Poly(11, 1, 15.5, 4.5, 11, 8), Poly(11, 8, 15.5, 11.5, 11, 15)), MT, MK);
        c.Save(Path.Combine(d, "i_shuffle.png"), S);

        // repeat / repeat-one
        Mask rep = Or(Seg(3.5, 5, 10.5, 5, 2), Seg(3.5, 5, 3.5, 9, 2), Poly(10, 1.5, 14, 5, 10, 8.5),
                      Seg(5.5, 11.5, 12.5, 11.5, 2), Seg(12.5, 7.5, 12.5, 11.5, 2), Poly(6, 8, 2, 11.5, 6, 15));
        c = NewIcon(); c.ShapeO(rep, MT, MK); c.Save(Path.Combine(d, "i_repeat.png"), S);
        c = NewIcon(); c.ShapeO(rep, MT, MK);
        c.Rect(7, 6, 2, 1, PD); c.Rect(8, 7, 1, 3, PD);
        c.Save(Path.Combine(d, "i_repeat1.png"), S);

        // back / refresh / search (small header buttons)
        c = NewIcon();
        c.ShapeO(Or(Poly(1.5, 8, 8, 2, 8, 14), Seg(7, 8, 14, 8, 3.2)), LV, OL);
        c.Save(Path.Combine(d, "i_back.png"), S);
        c = NewIcon();
        c.ShapeO(Or(And(Ring(8, 8.5, 4, 6), Not(Box(8, 0, 8, 7.5))), Poly(8, 0.5, 13, 4, 8, 8)), MT, MK);
        c.Save(Path.Combine(d, "i_refresh.png"), S);
        c = NewIcon();
        c.ShapeO(Or(Ring(6.5, 6.5, 3, 5), Seg(10, 10, 14, 14, 2.6)), LV, OL);
        c.Save(Path.Combine(d, "i_search.png"), S);

        // tile labels (scale 2)
        string[][] tl = {
            new string[] { "t_album", "ALBUM" }, new string[] { "t_artist", "NGHỆ SĨ" }, new string[] { "t_song", "BÀI HÁT" },
            new string[] { "t_fav", "YÊU THÍCH" }, new string[] { "t_now", "ĐANG PHÁT" },
            new string[] { "t_shuffle", "TRỘN" }, new string[] { "t_prev", "LÙI" }, new string[] { "t_play", "PHÁT" },
            new string[] { "t_pause", "DỪNG" }, new string[] { "t_next", "TIẾP" }, new string[] { "t_repeat", "LẶP" },
            new string[] { "t_repeat1", "LẶP 1" }, new string[] { "t_like", "THÍCH" }, new string[] { "t_shuffle_all", "TRỘN BÀI" },
        };
        foreach (string[] l in tl) Text(l[1], "Verdana", 10, false, IN, 0, 12).Save(Path.Combine(d, l[0] + ".png"), 2);
    }

    static Cv Vinyl()
    {
        Cv c = new Cv(56, 56);
        c.Shape(Circle(28, 28, 27.5), VN, VN);
        foreach (double r in new double[] { 24.5, 21.5, 18.5, 15.5 }) c.Shape(Ring(28, 28, r - 0.5, r + 0.5), VG, NONE);
        // shine
        Mask shine = And(Ring(28, 28, 19, 25), Poly(28, 28, 2, 6, 10, 0));
        c.Shape(shine, C("#6A5C88"), NONE);
        Mask shine2 = And(Ring(28, 28, 19, 25), Poly(28, 28, 54, 50, 46, 56));
        c.Shape(shine2, C("#5A4C77"), NONE);
        c.Shape(Circle(28, 28, 10), PK, PD);
        c.Shape(Heart(28, 25.5, 3.2), PL, NONE);
        c.Shape(Circle(28, 31, 1.3), WH, NONE);
        return c;
    }

    static Cv NoCover(int n)
    {
        Cv c = new Cv(n, n);
        c.Rect(0, 0, n, n, LL);
        double k = n / 60.0;
        c.ShapeO(Or(Seg(24 * k, 18 * k, 24 * k, 40 * k, 2.6 * k + 0.6), Seg(40 * k, 14 * k, 40 * k, 36 * k, 2.6 * k + 0.6),
                    Seg(24 * k, 18 * k, 40 * k, 13 * k, 5 * k + 0.8)), LD, NONE);
        c.Shape(Ellipse(19.5 * k, 41 * k, 6 * k, 4.8 * k), LD, NONE);
        c.Shape(Ellipse(35.5 * k, 37 * k, 6 * k, 4.8 * k), LD, NONE);
        return c;
    }

    static Cv AppIcon()
    {
        Cv c = new Cv(38, 38);
        c.Shape(RRect(0.5, 0.5, 37, 37, 6), CR, OL);
        for (int x = 3; x < 35; x += 3) for (int y = 3; y < 35; y += 3) if (c.Px[x, y] == CR) c.Set(x, y, CG);
        c.Shape(Circle(19, 20, 13.5), VN, VN);
        c.Shape(Ring(19, 20, 9.6, 10.4), VG, NONE);
        c.Shape(Ring(19, 20, 6.6, 7.2), VG, NONE);
        c.Shape(And(Ring(19, 20, 8, 12.5), Poly(19, 20, 3, 9, 9, 3)), C("#6A5C88"), NONE);
        c.Shape(Circle(19, 20, 5), PK, PD);
        c.Set(18, 19, WH); c.Set(19, 19, WH); c.Set(18, 20, WH); c.Set(19, 20, WH);
        c.Blit(HeartSprite(true), 26, 4);
        c.Rect(5, 4, 1, 3, LD); c.Rect(4, 5, 3, 1, LD);
        c.Rect(31, 31, 1, 3, MD); c.Rect(30, 32, 3, 1, MD);
        return c;
    }

    // ---- cozy pixel room (180 x 84 grid -> 720 x 336). Centre (x 52..128) stays free for the album cover ----
    static Cv Scene()
    {
        Cv c = new Cv(180, 84);
        Color bellyG = C("#D6EACB"), glass = C("#DCEDD0");

        // desk
        c.Rect(0, 70, 180, 14, LV);
        c.Rect(0, 70, 180, 1, OL);
        c.Rect(0, 71, 180, 1, LL);
        c.Rect(0, 79, 180, 5, LD);
        c.Rect(0, 79, 180, 1, OL);
        for (int x = 6; x < 180; x += 14) c.Rect(x, 75, 6, 1, LL);

        // --- left: hanging plant ---
        c.ShapeO(Or(Seg(16, 0, 9, 13, 0.9), Seg(16, 0, 23, 13, 0.9), Seg(16, 0, 16, 13, 0.9)), IS, NONE);
        c.ShapeO(Or(Seg(9, 21, 7, 44, 1), Seg(22, 21, 25, 38, 1), Seg(14, 22, 13, 32, 1)), MD, NONE);
        foreach (double[] lf in new double[][] { new double[] { 8.5, 28 }, new double[] { 6.5, 36 }, new double[] { 7.5, 43 }, new double[] { 24, 28 }, new double[] { 25.5, 36 }, new double[] { 12.5, 30 } })
            c.Shape(Ellipse(lf[0], lf[1], 2.2, 1.6), MT, MK);
        c.Shape(Or(Ellipse(10, 11, 4, 2.5), Ellipse(22, 11, 4, 2.5), Ellipse(16, 9, 3, 4), Ellipse(12, 7, 2.4, 3.2), Ellipse(20, 7, 2.4, 3.2)), MT, MK);
        c.Shape(Poly(7, 13, 25, 13, 23, 23, 9, 23), LL, OL);
        c.Rect(8, 16, 16, 1, LD);
        c.Rect(10, 19, 2, 1, PK); c.Rect(15, 19, 2, 1, PK); c.Rect(20, 19, 2, 1, PK);

        // picture frame with heart
        c.Shape(Box(31, 18, 18, 19), PL, OL);
        c.Rect(33, 20, 14, 1, LL); c.Rect(33, 34, 14, 1, LL); c.Rect(33, 20, 1, 15, LL); c.Rect(46, 20, 1, 15, LL);
        c.Blit(HeartSprite(true), 36, 24);

        // side table + frog plushie
        c.Shape(Box(0, 57, 38, 4), LL, OL);
        c.Rect(4, 61, 2, 9, OL); c.Rect(32, 61, 2, 9, OL);
        c.Shape(Or(Ellipse(19, 49.5, 12, 7.5), Circle(11.5, 42.5, 4), Circle(26.5, 42.5, 4)), MT, MK);
        c.Shape(Ellipse(19, 53, 6.5, 3.5), bellyG, NONE);
        c.Rect(10, 42, 2, 2, IN); c.Rect(26, 42, 2, 2, IN);
        c.Set(10, 42, WH); c.Set(26, 42, WH);
        c.Rect(7, 47, 3, 1, PK); c.Rect(28, 47, 3, 1, PK);
        c.Set(16, 47, IN); c.Set(17, 48, IN); c.Set(18, 48, IN); c.Set(19, 48, IN); c.Set(20, 48, IN); c.Set(21, 47, IN);

        // --- right: window ---
        c.Shape(Box(130, 2, 46, 42), glass, OL);
        c.Rect(131, 3, 44, 2, LD); c.Rect(131, 41, 44, 2, LD); c.Rect(131, 3, 2, 40, LD); c.Rect(173, 3, 2, 40, LD);
        c.Rect(152, 3, 2, 40, LD);
        c.Shape(Box(127, 44, 52, 3), LL, OL);
        c.Shape(Circle(166, 13, 3.6), glass, LD);
        foreach (int[] rr in new int[][] { new int[] { 166, 7 }, new int[] { 166, 19 }, new int[] { 160, 13 }, new int[] { 172, 13 }, new int[] { 162, 9 }, new int[] { 170, 9 }, new int[] { 162, 17 }, new int[] { 170, 17 } })
            c.Set(rr[0], rr[1], LD);
        // jar
        c.Shape(RRect(135, 24, 14, 17, 2.5), MT, MK);
        c.Shape(Box(136.5, 21, 11, 3), MD, MK);
        for (int x = 137; x < 147; x += 2) { c.Set(x, 29, MD); c.Set(x + 1, 30, MD); c.Set(x, 35, MD); c.Set(x + 1, 36, MD); }
        c.Set(137, 26, WH); c.Set(137, 27, WH);
        // pink pot
        c.Shape(Ellipse(164, 34.5, 8.5, 6.3), PK, PD);
        c.Shape(Box(158, 27, 12, 2), PD, PD);
        for (int x = 158; x < 171; x += 3) { c.Set(x, 33, PL); c.Set(x + 1, 34, PL); }
        for (int x = 159; x < 170; x += 3) c.Set(x, 37, PD);
        for (int x = 130; x < 180; x += 8) c.Rect(x, 48, 1, 22, LL);

        // mug with steam
        c.Shape(Ring(160, 61.5, 3, 5.2), LV, OL);
        c.Shape(RRect(141, 53, 18, 17, 2), LV, OL);
        c.Rect(142, 54, 16, 1, LL);
        c.Blit(HeartSprite(true), 145, 58);
        c.Rect(140, 69, 20, 1, OL);
        int[] sx = { 146, 152 };
        foreach (int x0 in sx) for (int k = 0; k < 6; k++) c.Set(x0 + ((k / 2) % 2), 46 + k, IS);

        // sparkles
        c.Rect(60, 6, 1, 5, PK); c.Rect(58, 8, 5, 1, PK);
        c.Rect(121, 14, 1, 5, LD); c.Rect(119, 16, 5, 1, LD);
        return c;
    }
}
