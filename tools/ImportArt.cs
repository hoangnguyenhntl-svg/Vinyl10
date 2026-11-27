// Turns the ChatGPT-generated art (tools/art/*.png) into app assets:
//  - room.png  : room scene cropped + scaled to 720 px wide, cream wall made transparent
//  - icon sheet: 4x4 sheet sliced into separate icons, background removed, scaled to fit
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Collections.Generic;

public static class ImportArt
{
    static Color CR = ColorTranslator.FromHtml("#EFF1C9");

    static int Dist(Color a, Color b) { return Math.Abs(a.R - b.R) + Math.Abs(a.G - b.G) + Math.Abs(a.B - b.B); }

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

    // flood-fill from the given seeds; every reached pixel close to bg becomes transparent
    static void KeyOut(Bitmap b, Color bg, int tol, List<Point> seeds)
    {
        int w = b.Width, h = b.Height;
        bool[,] seen = new bool[w, h];
        Stack<Point> st = new Stack<Point>(seeds);
        while (st.Count > 0)
        {
            Point p = st.Pop();
            if (p.X < 0 || p.Y < 0 || p.X >= w || p.Y >= h || seen[p.X, p.Y]) continue;
            seen[p.X, p.Y] = true;
            Color c = b.GetPixel(p.X, p.Y);
            if (c.A == 0 || Dist(c, bg) > tol) continue;
            b.SetPixel(p.X, p.Y, Color.Transparent);
            st.Push(new Point(p.X + 1, p.Y)); st.Push(new Point(p.X - 1, p.Y));
            st.Push(new Point(p.X, p.Y + 1)); st.Push(new Point(p.X, p.Y - 1));
        }
        // soften the fringe: pixels next to the hole that are still cream-ish get half alpha
        Bitmap copy = (Bitmap)b.Clone();
        for (int x = 1; x < w - 1; x++) for (int y = 1; y < h - 1; y++)
        {
            Color c = copy.GetPixel(x, y);
            if (c.A == 0 || Dist(c, bg) > tol * 2) continue;
            if (copy.GetPixel(x + 1, y).A == 0 || copy.GetPixel(x - 1, y).A == 0 || copy.GetPixel(x, y + 1).A == 0 || copy.GetPixel(x, y - 1).A == 0)
                b.SetPixel(x, y, Color.FromArgb(110, c.R, c.G, c.B));
        }
        copy.Dispose();
    }

    static List<Point> Border(int w, int h)
    {
        List<Point> s = new List<Point>();
        for (int x = 0; x < w; x++) { s.Add(new Point(x, 0)); s.Add(new Point(x, h - 1)); }
        for (int y = 0; y < h; y++) { s.Add(new Point(0, y)); s.Add(new Point(w - 1, y)); }
        return s;
    }

    static Rectangle Bounds(Bitmap b)
    {
        int minX = b.Width, minY = b.Height, maxX = -1, maxY = -1;
        for (int x = 0; x < b.Width; x++) for (int y = 0; y < b.Height; y++)
            if (b.GetPixel(x, y).A > 40) { minX = Math.Min(minX, x); minY = Math.Min(minY, y); maxX = Math.Max(maxX, x); maxY = Math.Max(maxY, y); }
        if (maxX < 0) return new Rectangle(0, 0, b.Width, b.Height);
        return new Rectangle(minX, minY, maxX - minX + 1, maxY - minY + 1);
    }

    // ---------------- room ----------------
    // cropTop: first source row kept. Returns the album-frame rectangle (in output px) via Console.
    public static string Room(string srcPath, string outPath, int cropTop, int outW, int frameX, int frameY)
    {
        using (Bitmap src = new Bitmap(srcPath))
        {
            Rectangle crop = new Rectangle(0, cropTop, src.Width, src.Height - cropTop);
            int outH = (int)Math.Round(crop.Height * (double)outW / crop.Width);
            Bitmap b = Scale(src, crop, outW, outH);
            Color wall = b.GetPixel(outW / 2, 4);
            KeyOut(b, wall, 40, Border(outW, outH));
            b.Save(outPath, ImageFormat.Png);

            // locate the empty picture frame (light pink area) around the hint point
            int fx = (int)(frameX * (double)outW / src.Width), fy = (int)((frameY - cropTop) * (double)outW / src.Width);
            Color pink = b.GetPixel(fx, fy);
            int minX = fx, maxX = fx, minY = fy, maxY = fy;
            while (minX > 0 && Dist(b.GetPixel(minX - 1, fy), pink) < 40) minX--;
            while (maxX < outW - 1 && Dist(b.GetPixel(maxX + 1, fy), pink) < 40) maxX++;
            while (minY > 0 && Dist(b.GetPixel(fx, minY - 1), pink) < 40) minY--;
            while (maxY < outH - 1 && Dist(b.GetPixel(fx, maxY + 1), pink) < 40) maxY++;
            b.Dispose();
            return outW + "x" + outH + " frame=" + minX + "," + minY + "," + (maxX - minX + 1) + "," + (maxY - minY + 1);
        }
    }

    // ---------------- icon sheet ----------------
    public static void Icons(string srcPath, string outDir, string[] names, int cols, int rows, int box)
    {
        using (Bitmap src = new Bitmap(srcPath))
        {
            double cw = src.Width / (double)cols, ch = src.Height / (double)rows;
            for (int r = 0; r < rows; r++) for (int c = 0; c < cols; c++)
            {
                string name = names[r * cols + c];
                if (string.IsNullOrEmpty(name)) continue;
                Rectangle cell = new Rectangle((int)(c * cw), (int)(r * ch), (int)cw, (int)ch);
                Bitmap big = src.Clone(cell, PixelFormat.Format32bppArgb);
                Color bg = big.GetPixel(3, 3);
                KeyOut(big, bg, 46, Border(big.Width, big.Height));
                Rectangle bb = Bounds(big);
                double k = Math.Min(box / (double)bb.Width, box / (double)bb.Height);
                int w = Math.Max(1, (int)Math.Round(bb.Width * k)), h = Math.Max(1, (int)Math.Round(bb.Height * k));
                Bitmap small = Scale(big, bb, w, h);
                Bitmap outB = new Bitmap(box, box, PixelFormat.Format32bppArgb);
                using (Graphics g = Graphics.FromImage(outB))
                {
                    g.Clear(Color.Transparent);
                    g.DrawImage(small, (box - w) / 2, (box - h) / 2, w, h);
                }
                outB.Save(Path.Combine(outDir, name + ".png"), ImageFormat.Png);
                small.Dispose(); outB.Dispose(); big.Dispose();
            }
        }
    }

    // recolour the light fill of an icon (e.g. the cream sparkle -> pink)
    public static void Tint(string inPath, string outPath, string hex)
    {
        Color t = ColorTranslator.FromHtml(hex);
        using (Bitmap b = new Bitmap(inPath))
        {
            for (int x = 0; x < b.Width; x++) for (int y = 0; y < b.Height; y++)
            {
                Color c = b.GetPixel(x, y);
                if (c.A == 0) continue;
                int lum = (c.R + c.G + c.B) / 3;
                if (lum > 200) b.SetPixel(x, y, Color.FromArgb(c.A, t.R, t.G, t.B));
            }
            b.Save(outPath, ImageFormat.Png);
        }
    }
}
