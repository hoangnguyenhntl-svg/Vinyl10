// Extra assets for the ONYX scene mockups (G:\Muzix app bb10\Ảnh ChatGPT 22_57_*.png):
// header logo, vertical "more", palette icon, visualizer mode thumbnails, 720x720 splash.
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Drawing.Text;

public static class OnyxScenes
{
    static Color C(string h) { return ColorTranslator.FromHtml(h); }

    static Bitmap Resize(Image src, int w, int h)
    {
        Bitmap b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(b))
        {
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.DrawImage(src, 0, 0, w, h);
        }
        return b;
    }

    public static void Logo(string iconPath, string dir)
    {
        using (Bitmap src = new Bitmap(iconPath))
        using (Bitmap b = Resize(src, 48, 48)) b.Save(Path.Combine(dir, "logo.png"), ImageFormat.Png);
    }

    public static void RotateIcon(string dir, string from, string to)
    {
        foreach (string p in new string[] { "o_", "os_" })
            using (Bitmap b = new Bitmap(Path.Combine(dir, p + from + ".png")))
            using (Bitmap c = new Bitmap(b))
            {
                c.RotateFlip(RotateFlipType.Rotate90FlipNone);
                c.Save(Path.Combine(dir, p + to + ".png"), ImageFormat.Png);
            }
    }

    // white quarter-disc corners (tinted in QML) for OxCard: rounded cards without 9-slice
    // corner PATCHES for OxCard: S x S image, quarter disc of radius R = 0.8 S at the outer corner,
    // the remaining inner strip filled solid, so the patch overlaps the card body (no seams)
    public static void Corners(string dir)
    {
        int S = 40, R = 32, ss = 8;
        string[] names = { "corner_tl", "corner_tr", "corner_bl", "corner_br" };
        for (int k = 0; k < 4; k++)
        {
            using (Bitmap big = new Bitmap(S * ss, S * ss, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(big))
                using (Brush w = new SolidBrush(Color.White))
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.Clear(Color.Transparent);
                    // build for TL, then flip
                    g.FillEllipse(w, 0, 0, 2 * R * ss, 2 * R * ss);
                    g.SmoothingMode = SmoothingMode.None;
                    g.FillRectangle(w, R * ss, 0, (S - R) * ss, S * ss);
                    g.FillRectangle(w, 0, R * ss, S * ss, (S - R) * ss);
                }
                if (k == 1) big.RotateFlip(RotateFlipType.RotateNoneFlipX);
                if (k == 2) big.RotateFlip(RotateFlipType.RotateNoneFlipY);
                if (k == 3) big.RotateFlip(RotateFlipType.RotateNoneFlipXY);
                using (Bitmap s = Resize(big, S, S)) s.Save(Path.Combine(dir, names[k] + ".png"), ImageFormat.Png);
            }
        }
    }

    public static void CornersOld(string dir)
    {
        int n = 32, ss = 8;
        string[] names = { "corner_tl", "corner_tr", "corner_bl", "corner_br" };
        for (int k = 0; k < 4; k++)
        {
            using (Bitmap big = new Bitmap(n * ss, n * ss, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(big))
                using (Brush w = new SolidBrush(Color.White))
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.Clear(Color.Transparent);
                    int R = n * ss;
                    // centre of the disc = inner corner of the tile
                    int cx = (k == 0 || k == 2) ? R : 0;
                    int cy = (k == 0 || k == 1) ? R : 0;
                    g.FillEllipse(w, cx - R, cy - R, 2 * R, 2 * R);
                }
                using (Bitmap s = Resize(big, n, n)) s.Save(Path.Combine(dir, names[k] + ".png"), ImageFormat.Png);
            }
        }
    }

    // ChatGPT visualizer art: backdrop cropped to the Visualize area (720x390, horizon at y=300)
    // and the 2x2 mode thumbnail sheet split into viz_t0..viz_t3 (160 px)
    public static void VizArt(string backdrop, string thumbs, string dir)
    {
        using (Bitmap src = new Bitmap(backdrop))
        {
            // horizon line of the generated backdrop: brightest row between 45% and 75% height
            int best = src.Height / 2; double bestV = -1;
            for (int y = src.Height * 45 / 100; y < src.Height * 75 / 100; y++)
            {
                double v = 0;
                for (int x = src.Width / 4; x < src.Width * 3 / 4; x += 8)
                { Color c = src.GetPixel(x, y); v += c.R + c.G + c.B; }
                if (v > bestV) { bestV = v; best = y; }
            }
            int ch = (int)Math.Round(src.Width * 390.0 / 720.0);
            int top = Math.Max(0, Math.Min(src.Height - ch, best - (int)Math.Round(ch * 300.0 / 390.0)));
            using (Bitmap b = new Bitmap(720, 390, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(b))
                {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                    g.DrawImage(src, new Rectangle(0, 0, 720, 390), new Rectangle(0, top, src.Width, ch), GraphicsUnit.Pixel);
                }
                b.Save(Path.Combine(dir, "viz_bg.png"), ImageFormat.Png);
            }
        }
        using (Bitmap src = new Bitmap(thumbs))
        {
            int cw = src.Width / 2, chh = src.Height / 2;
            for (int k = 0; k < 4; k++)
            {
                // each tile sits inside its quarter with a black margin: crop to the non-black bounds
                Rectangle q = new Rectangle((k % 2) * cw, (k / 2) * chh, cw, chh);
                int minX = q.Right, minY = q.Bottom, maxX = q.X, maxY = q.Y;
                for (int x = q.X; x < q.Right; x += 2) for (int y = q.Y; y < q.Bottom; y += 2)
                {
                    Color c = src.GetPixel(x, y);
                    if (c.R + c.G + c.B > 60) { if (x < minX) minX = x; if (y < minY) minY = y; if (x > maxX) maxX = x; if (y > maxY) maxY = y; }
                }
                Rectangle r = Rectangle.FromLTRB(minX, minY, maxX + 1, maxY + 1);
                int side = Math.Max(r.Width, r.Height);
                Rectangle sq = new Rectangle(r.X + (r.Width - side) / 2, r.Y + (r.Height - side) / 2, side, side);
                using (Bitmap b = new Bitmap(160, 160, PixelFormat.Format32bppArgb))
                {
                    using (Graphics g = Graphics.FromImage(b))
                    {
                        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                        g.DrawImage(src, new Rectangle(0, 0, 160, 160), sq, GraphicsUnit.Pixel);
                    }
                    // black outside the rounded tile -> transparent
                    for (int x = 0; x < 160; x++) for (int y = 0; y < 160; y++)
                    {
                        Color c = b.GetPixel(x, y);
                        int m = Math.Max(c.R, Math.Max(c.G, c.B));
                        if (m < 14) b.SetPixel(x, y, Color.Transparent);
                    }
                    b.Save(Path.Combine(dir, "viz_t" + k + ".png"), ImageFormat.Png);
                }
            }
        }
    }

    // palette (Giao diện) in the same rounded line style
    public static void Palette(string dir)
    {
        using (Bitmap b = new Bitmap(256, 256, PixelFormat.Format32bppArgb))
        {
            using (Graphics g = Graphics.FromImage(b))
            using (Pen p = new Pen(Color.White, 16))
            using (Brush w = new SolidBrush(Color.White))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                p.LineJoin = LineJoin.Round; p.StartCap = LineCap.Round; p.EndCap = LineCap.Round;
                // palette outline: big circle with a thumb notch
                g.DrawArc(p, 30, 30, 196, 196, 60, 290);
                g.DrawBezier(p, 159, 211, 140, 190, 150, 160, 180, 165);
                g.DrawBezier(p, 180, 165, 210, 170, 225, 160, 226, 128);
                g.FillEllipse(w, 70, 100, 30, 30);
                g.FillEllipse(w, 105, 62, 30, 30);
                g.FillEllipse(w, 155, 75, 30, 30);
                g.FillEllipse(w, 80, 150, 30, 30);
            }
            foreach (int s in new int[] { 48, 32 })
                using (Bitmap r = Resize(b, s, s)) r.Save(Path.Combine(dir, (s == 48 ? "o_" : "os_") + "palette.png"), ImageFormat.Png);
        }
    }

    static GraphicsPath RR(RectangleF r, float rad)
    {
        GraphicsPath p = new GraphicsPath(); float d = rad * 2;
        p.AddArc(r.X, r.Y, d, d, 180, 90); p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90); p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        p.CloseFigure(); return p;
    }

    static void DrawBars(Graphics g, float x, float y, float w, float h, int n, bool mirror)
    {
        float bw = (w - (n - 1) * 3f) / n;
        for (int i = 0; i < n; i++)
        {
            double t = i / (double)(n - 1);
            float v = (float)(0.25 + 0.7 * Math.Abs(Math.Sin(t * 6.5 + 0.6)) * (1 - 0.35 * t));
            float bh = Math.Max(4, v * (mirror ? h : h));
            float top = mirror ? y + (h - bh) / 2 : y + h - bh;
            Color c = Color.FromArgb(255,
                (int)(0xC0 + (0x00 - 0xC0) * t), (int)(0x26 + (0xDD - 0x26) * t), (int)(0xD3 + (0xF5 - 0xD3) * t));
            using (Brush b = new SolidBrush(c))
            using (GraphicsPath p = RR(new RectangleF(x + i * (bw + 3), top, bw, bh), Math.Min(bw / 2 - 0.1f, 3)))
                g.FillPath(b, p);
        }
    }

    // 112x112 mode thumbnails (transparent background, shown on a card)
    public static void VizThumbs(string dir)
    {
        string[] names = { "viz_bars", "viz_mirror" };
        for (int k = 0; k < 2; k++)
            using (Bitmap b = new Bitmap(112, 112, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(b))
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.Clear(Color.Transparent);
                    DrawBars(g, 18, 26, 76, 60, 9, k == 1);
                }
                b.Save(Path.Combine(dir, names[k] + ".png"), ImageFormat.Png);
            }
    }

    // 720x720 splash like scene 2: app icon, "ONYX Music", subtitle, glowing bars, "Đang khởi động..."
    public static void Splash(string bgPath, string iconPath, string outPath)
    {
        using (Bitmap bmp = new Bitmap(720, 720, PixelFormat.Format24bppRgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            using (Bitmap bg = new Bitmap(bgPath)) g.DrawImage(bg, 0, 0, 720, 720);
            using (Bitmap ic = new Bitmap(iconPath)) g.DrawImage(ic, 270, 70, 180, 180);
            using (Font f = new Font("Segoe UI", 62, FontStyle.Bold, GraphicsUnit.Pixel))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Near })
            {
                SizeF a = g.MeasureString("ONYX ", f), m = g.MeasureString("Music", f);
                float x = (720 - (a.Width + m.Width - 18)) / 2;
                using (Brush w = new SolidBrush(C("#F5F2FF"))) g.DrawString("ONYX ", f, w, x, 270);
                using (LinearGradientBrush lg = new LinearGradientBrush(new PointF(x + a.Width - 18, 0), new PointF(x + a.Width + m.Width, 0), C("#C084FC"), C("#E879F9")))
                    g.DrawString("Music", f, lg, x + a.Width - 18, 270);
            }
            using (Font f = new Font("Segoe UI", 26, FontStyle.Regular, GraphicsUnit.Pixel))
            using (Brush b = new SolidBrush(C("#D8D0EE")))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center })
                g.DrawString("Trình phát nhạc offline cho\nBlackBerry Q20", f, b, new RectangleF(0, 360, 720, 80), sf);
            // glow line + bars
            using (LinearGradientBrush lg = new LinearGradientBrush(new PointF(120, 0), new PointF(600, 0), Color.FromArgb(0, 0xC0, 0x26, 0xD3), C("#00DDF5")))
            {
                ColorBlend cb = new ColorBlend();
                cb.Colors = new Color[] { Color.FromArgb(0, 0xC0, 0x26, 0xD3), C("#C026D3"), C("#7C3AED"), C("#00DDF5"), Color.FromArgb(0, 0, 0xDD, 0xF5) };
                cb.Positions = new float[] { 0f, 0.25f, 0.5f, 0.75f, 1f };
                lg.InterpolationColors = cb;
                g.FillRectangle(lg, 120, 548, 480, 3);
            }
            DrawBars(g, 230, 455, 260, 92, 22, false);
            // static ring + text
            using (Pen p = new Pen(C("#2E2650"), 5)) g.DrawEllipse(p, 340, 590, 40, 40);
            using (Pen p = new Pen(C("#A855F7"), 5)) { p.StartCap = LineCap.Round; p.EndCap = LineCap.Round; g.DrawArc(p, 340, 590, 40, 40, -90, 250); }
            using (Font f = new Font("Segoe UI", 22, FontStyle.Regular, GraphicsUnit.Pixel))
            using (Brush b = new SolidBrush(C("#A79CC0")))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center })
                g.DrawString("Đang khởi động...", f, b, new RectangleF(0, 645, 720, 40), sf);
            bmp.Save(outPath, ImageFormat.Png);
        }
    }
}
