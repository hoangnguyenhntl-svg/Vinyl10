// Imports the ChatGPT-generated ONYX art (tools/art_onyx/*.png) into assets/images/onyx.
// Line icons are white on black: luminance becomes alpha (clean anti-aliased edges, tintable
// in QML with ImageView.filterColor). Also builds rounded "card" 9-slice backgrounds.
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;

public static class OnyxImport
{
    static Bitmap Scale(Bitmap src, Rectangle crop, int w, int h)
    {
        Bitmap b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(b))
        {
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.CompositingMode = CompositingMode.SourceCopy;
            using (ImageAttributes ia = new ImageAttributes())
            {
                ia.SetWrapMode(WrapMode.TileFlipXY);
                g.DrawImage(src, new Rectangle(0, 0, w, h), crop.X, crop.Y, crop.Width, crop.Height, GraphicsUnit.Pixel, ia);
            }
        }
        return b;
    }

    // white-on-black cell -> white with alpha = luminance
    static Bitmap LumaToAlpha(Bitmap cell)
    {
        Bitmap b = new Bitmap(cell.Width, cell.Height, PixelFormat.Format32bppArgb);
        for (int x = 0; x < cell.Width; x++) for (int y = 0; y < cell.Height; y++)
        {
            Color c = cell.GetPixel(x, y);
            int a = Math.Max(c.R, Math.Max(c.G, c.B));
            a = a < 40 ? 0 : Math.Min(255, (a - 40) * 255 / 200);
            b.SetPixel(x, y, Color.FromArgb(a, 255, 255, 255));
        }
        return b;
    }

    static Rectangle Bounds(Bitmap b, int thr)
    {
        int minX = b.Width, minY = b.Height, maxX = -1, maxY = -1;
        for (int x = 0; x < b.Width; x++) for (int y = 0; y < b.Height; y++)
            if (b.GetPixel(x, y).A > thr) { if (x < minX) minX = x; if (y < minY) minY = y; if (x > maxX) maxX = x; if (y > maxY) maxY = y; }
        if (maxX < 0) return new Rectangle(0, 0, b.Width, b.Height);
        return new Rectangle(minX, minY, maxX - minX + 1, maxY - minY + 1);
    }

    static void SaveIcon(Bitmap alpha, Rectangle bb, string dir, string name)
    {
        int[] sizes = { 48, 32 };
        string[] pre = { "o_", "os_" };
        for (int i = 0; i < 2; i++)
        {
            int box = sizes[i], inner = (int)(box * 0.86);
            double k = Math.Min(inner / (double)bb.Width, inner / (double)bb.Height);
            int w = Math.Max(1, (int)Math.Round(bb.Width * k)), h = Math.Max(1, (int)Math.Round(bb.Height * k));
            using (Bitmap s = Scale(alpha, bb, w, h))
            using (Bitmap o = new Bitmap(box, box, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(o)) { g.Clear(Color.Transparent); g.DrawImage(s, (box - w) / 2, (box - h) / 2, w, h); }
                o.Save(Path.Combine(dir, pre[i] + name + ".png"), ImageFormat.Png);
            }
        }
    }

    public static void Icons(string sheet, string dir, string[] names)
    {
        using (Bitmap src = new Bitmap(sheet))
        {
            double cw = src.Width / 4.0, ch = src.Height / 4.0;
            for (int r = 0; r < 4; r++) for (int c = 0; c < 4; c++)
            {
                string name = names[r * 4 + c];
                if (string.IsNullOrEmpty(name)) continue;
                Rectangle cell = new Rectangle((int)(c * cw) + 4, (int)(r * ch) + 4, (int)cw - 8, (int)ch - 8);
                using (Bitmap part = src.Clone(cell, PixelFormat.Format32bppArgb))
                using (Bitmap a = LumaToAlpha(part))
                    SaveIcon(a, Bounds(a, 30), dir, name);
            }
        }
    }

    // a few icons the sheets do not contain, drawn as rounded white strokes in the same style
    public static void VectorIcons(string dir)
    {
        string[] names = { "library", "refresh", "info" };
        foreach (string n in names)
        {
            using (Bitmap b = new Bitmap(256, 256, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(b))
                using (Pen p = new Pen(Color.White, 18))
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.Clear(Color.Transparent);
                    p.StartCap = LineCap.Round; p.EndCap = LineCap.Round; p.LineJoin = LineJoin.Round;
                    if (n == "library")
                    {
                        g.DrawLine(p, 60, 50, 60, 206);
                        g.DrawLine(p, 108, 50, 108, 206);
                        g.DrawLine(p, 150, 62, 196, 200);
                    }
                    else if (n == "refresh")
                    {
                        g.DrawArc(p, 48, 48, 160, 160, -60, 300);
                        g.DrawLine(p, 190, 40, 190, 86);
                        g.DrawLine(p, 190, 86, 146, 86);
                    }
                    else
                    {
                        g.DrawEllipse(p, 40, 40, 176, 176);
                        g.DrawLine(p, 128, 120, 128, 172);
                        using (Brush w = new SolidBrush(Color.White)) g.FillEllipse(w, 116, 76, 24, 24);
                    }
                }
                SaveIcon(b, Bounds(b, 30), dir, n);
            }
        }
    }

    public static void Picture(string srcPath, string outPath, int w, int h, double cropTopFrac, double cropHFrac)
    {
        using (Bitmap src = new Bitmap(srcPath))
        {
            int ch = (int)(src.Height * cropHFrac);
            int cy = (int)(src.Height * cropTopFrac);
            // keep aspect: crop width to match w/h
            int cw = (int)Math.Round(ch * (double)w / h);
            if (cw > src.Width)
            {   // too wide: keep the full width, shrink the height around the same centre
                cw = src.Width;
                int nh = (int)Math.Round(cw * (double)h / w);
                cy += (ch - nh) / 2; ch = nh;
            }
            int cx = (src.Width - cw) / 2;
            using (Bitmap b = Scale(src, new Rectangle(cx, cy, cw, ch), w, h)) b.Save(outPath, ImageFormat.Png);
        }
    }

    // make the corners of a picture transparent (rounded rect), like the C++ cover cache
    public static void RoundCorners(string path, float radius)
    {
        Bitmap outB;
        using (Bitmap src = new Bitmap(path))
        {
            outB = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
            using (Graphics g = Graphics.FromImage(outB))
            using (GraphicsPath gp = RoundRect(new RectangleF(0, 0, src.Width, src.Height), radius))
            using (TextureBrush tb = new TextureBrush(src))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                g.FillPath(tb, gp);
            }
        }
        outB.Save(path, ImageFormat.Png);
        outB.Dispose();
    }

    // darken the left part of a picture so overlaid text stays readable
    public static void ShadeLeft(string path, double frac, int maxAlpha)
    {
        Bitmap b;
        using (Bitmap src = new Bitmap(path)) b = new Bitmap(src);
        using (Graphics g = Graphics.FromImage(b))
        {
            int w = (int)(b.Width * frac);
            using (LinearGradientBrush lg = new LinearGradientBrush(new Point(0, 0), new Point(w + 1, 0),
                Color.FromArgb(maxAlpha, 8, 6, 18), Color.FromArgb(0, 8, 6, 18)))
                g.FillRectangle(lg, 0, 0, w, b.Height);
        }
        b.Save(path, ImageFormat.Png);
        b.Dispose();
    }

    // app icon: crop to the squircle (non-background pixels), then scale
    public static void AppIcon(string srcPath, string iconPath, string hubDir)
    {
        using (Bitmap src = new Bitmap(srcPath))
        {
            Color bg = src.GetPixel(4, 4);
            int minX = src.Width, minY = src.Height, maxX = -1, maxY = -1;
            for (int x = 0; x < src.Width; x += 2) for (int y = 0; y < src.Height; y += 2)
            {
                Color c = src.GetPixel(x, y);
                if (Math.Abs(c.R - bg.R) + Math.Abs(c.G - bg.G) + Math.Abs(c.B - bg.B) > 60)
                { if (x < minX) minX = x; if (y < minY) minY = y; if (x > maxX) maxX = x; if (y > maxY) maxY = y; }
            }
            int side = Math.Max(maxX - minX, maxY - minY) + 4;
            Rectangle crop = new Rectangle(Math.Max(0, (minX + maxX - side) / 2), Math.Max(0, (minY + maxY - side) / 2), side, side);
            using (Bitmap sq = Scale(src, crop, 512, 512))
            {
                // make the outside of the squircle transparent (rounded-rect mask)
                Bitmap m = new Bitmap(512, 512, PixelFormat.Format32bppArgb);
                using (Graphics g = Graphics.FromImage(m))
                using (GraphicsPath gp = RoundRect(new RectangleF(1, 1, 510, 510), 112))
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.Clear(Color.Transparent);
                    using (TextureBrush tb = new TextureBrush(sq)) g.FillPath(tb, gp);
                }
                using (Bitmap i114 = Scale(m, new Rectangle(0, 0, 512, 512), 114, 114)) i114.Save(iconPath, ImageFormat.Png);
                Directory.CreateDirectory(hubDir);
                using (Bitmap i72 = Scale(m, new Rectangle(0, 0, 512, 512), 72, 72))
                {
                    i72.Save(Path.Combine(hubDir, "ic_hub.png"), ImageFormat.Png);
                    i72.Save(Path.Combine(hubDir, "ic_hub_item.png"), ImageFormat.Png);
                }
                m.Dispose();
            }
        }
    }

    static GraphicsPath RoundRect(RectangleF r, float rad)
    {
        GraphicsPath p = new GraphicsPath();
        float d = rad * 2;
        p.AddArc(r.X, r.Y, d, d, 180, 90);
        p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
        p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        p.CloseFigure();
        return p;
    }

    // rounded card 9-slice backgrounds (anti-aliased, 2x supersampled)
    public static void Card(string dir, string name, string fillHex, int fillAlpha, string borderHex, float borderW, int radius)
    {
        int n = 64, ss = 4;
        using (Bitmap big = new Bitmap(n * ss, n * ss, PixelFormat.Format32bppArgb))
        {
            using (Graphics g = Graphics.FromImage(big))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                Color f = ColorTranslator.FromHtml(fillHex);
                float bw = borderW * ss;
                using (GraphicsPath gp = RoundRect(new RectangleF(bw / 2, bw / 2, n * ss - bw, n * ss - bw), radius * ss))
                {
                    using (Brush b = new SolidBrush(Color.FromArgb(fillAlpha, f))) g.FillPath(b, gp);
                    if (borderHex != null && borderW > 0)
                        using (Pen p = new Pen(ColorTranslator.FromHtml(borderHex), bw)) g.DrawPath(p, gp);
                }
            }
            using (Bitmap s = Scale(big, new Rectangle(0, 0, n * ss, n * ss), n, n)) s.Save(Path.Combine(dir, name + ".png"), ImageFormat.Png);
        }
        int m = radius + 4;
        File.WriteAllText(Path.Combine(dir, name + ".amd"),
            "#RimCascadesAssetMetaData version=1.0\nsource: \"" + name + ".png\"\nnineSliceMarginLeft: " + m + "\nnineSliceMarginTop: " + m +
            "\nnineSliceMarginRight: " + m + "\nnineSliceMarginBottom: " + m + "\n");
    }

    // spectrum bar: rounded caps, vertical gradient (bottom c1 -> top c2), 9-slice so the
    // caps keep their shape and the gradient stretches with the bar height
    public static void SpecBar(string dir, string name, string c1, string c2)
    {
        int w = 16, h = 96, ss = 4, r = 6;
        using (Bitmap big = new Bitmap(w * ss, h * ss, PixelFormat.Format32bppArgb))
        {
            using (Graphics g = Graphics.FromImage(big))
            using (LinearGradientBrush lg = new LinearGradientBrush(new Point(0, h * ss), new Point(0, 0), ColorTranslator.FromHtml(c1), ColorTranslator.FromHtml(c2)))
            using (GraphicsPath gp = RoundRect(new RectangleF(0, 0, w * ss, h * ss), r * ss))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                g.FillPath(lg, gp);
            }
            using (Bitmap s = Scale(big, new Rectangle(0, 0, w * ss, h * ss), w, h)) s.Save(Path.Combine(dir, name + ".png"), ImageFormat.Png);
        }
        File.WriteAllText(Path.Combine(dir, name + ".amd"),
            "#RimCascadesAssetMetaData version=1.0\nsource: \"" + name + ".png\"\nnineSliceMarginLeft: 7\nnineSliceMarginTop: " + r +
            "\nnineSliceMarginRight: 7\nnineSliceMarginBottom: " + r + "\n");
    }

    // white rounded end cap for spectrum bars (tinted in QML with filterColor); bottom = flipped
    public static void BarCaps(string dir)
    {
        int w = 16, h = 8, ss = 8;
        using (Bitmap big = new Bitmap(w * ss, h * ss, PixelFormat.Format32bppArgb))
        {
            using (Graphics g = Graphics.FromImage(big))
            using (Brush b = new SolidBrush(Color.White))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                g.FillEllipse(b, 0, 0, w * ss, h * ss * 2);   // top half of an ellipse
            }
            using (Bitmap s = Scale(big, new Rectangle(0, 0, w * ss, h * ss), w, h))
            {
                s.Save(Path.Combine(dir, "cap_top.png"), ImageFormat.Png);
                s.RotateFlip(RotateFlipType.RotateNoneFlipY);
                s.Save(Path.Combine(dir, "cap_bottom.png"), ImageFormat.Png);
            }
        }
    }

    public static void Circle(string dir, string name, int size, string c1, string c2)
    {
        int ss = 4, n = size * ss;
        using (Bitmap big = new Bitmap(n, n, PixelFormat.Format32bppArgb))
        {
            using (Graphics g = Graphics.FromImage(big))
            using (LinearGradientBrush lg = new LinearGradientBrush(new Point(0, 0), new Point(n, n), ColorTranslator.FromHtml(c1), ColorTranslator.FromHtml(c2)))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                g.FillEllipse(lg, 2, 2, n - 4, n - 4);
            }
            using (Bitmap s = Scale(big, new Rectangle(0, 0, n, n), size, size)) s.Save(Path.Combine(dir, name + ".png"), ImageFormat.Png);
        }
    }
}
