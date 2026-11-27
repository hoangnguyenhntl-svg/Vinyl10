// ONYX Music (dark neon pixel theme) assets: white pixel icons (tinted in QML with
// ImageView.filterColor), pixel headings, banner logo and the app / Hub icons.
// Uses the helpers in PixelArt.cs. Run by tools/make_onyx_assets.ps1.
using System;
using System.IO;
using System.Drawing;

public static class Onyx
{
    static Color W = Color.White;
    static Color TX = PA.C("#F5F2FF");
    static Color PU = PA.C("#A855F7");
    static Color MG = PA.C("#F329E8");
    static Color CY = PA.C("#00DDF5");
    static Color BG = PA.C("#0D0A19");
    static Color SF = PA.C("#191329");

    static void Icon(string d, string name, Mask m)
    {
        Cv c = new Cv(16, 16);
        c.ShapeO(m, W, Color.Transparent);
        c.Save(Path.Combine(d, "o_" + name + ".png"), 3);    // 48 px
        c.Save(Path.Combine(d, "os_" + name + ".png"), 2);   // 32 px
    }

    public static void Run(string d, string iconPath, string hubDir)
    {
        Directory.CreateDirectory(d);

        // ---------------- icons ----------------
        Icon(d, "home", PA.Or(PA.Poly(8, 1, 15.5, 8, 0.5, 8), PA.And(PA.Box(2.5, 7.5, 11, 7), PA.Not(PA.Box(6.5, 10, 3, 5)))));
        Icon(d, "library", PA.Or(PA.Box(1.5, 3, 3, 11.5), PA.Box(5.5, 1.5, 3, 13), PA.Poly(9.5, 4, 12.5, 3, 15.5, 13.5, 12.5, 14.5)));
        Icon(d, "player", PA.Poly(3.5, 1.5, 14.5, 8, 3.5, 14.5));
        Icon(d, "visual", PA.Or(PA.Box(0.5, 9, 2.6, 6), PA.Box(4.4, 5, 2.6, 10), PA.Box(8.3, 1, 2.6, 14), PA.Box(12.2, 7, 2.6, 8)));
        Mask gear = PA.Or(PA.Ring(8, 8, 2.2, 5.3), PA.Box(6.8, 0.5, 2.4, 3), PA.Box(6.8, 12.5, 2.4, 3), PA.Box(0.5, 6.8, 3, 2.4), PA.Box(12.5, 6.8, 3, 2.4),
                          PA.Seg(3, 3, 4.5, 4.5, 2.6), PA.Seg(13, 3, 11.5, 4.5, 2.6), PA.Seg(3, 13, 4.5, 11.5, 2.6), PA.Seg(13, 13, 11.5, 11.5, 2.6));
        Icon(d, "settings", gear);
        Icon(d, "search", PA.Or(PA.Ring(6.5, 6.5, 3, 5), PA.Seg(10, 10, 14.5, 14.5, 2.6)));
        Icon(d, "back", PA.Or(PA.Poly(1.5, 8, 8, 1.5, 8, 14.5), PA.Box(7, 6.5, 7.5, 3)));
        Icon(d, "song", PA.Or(PA.Seg(10.5, 2, 10.5, 11.5, 2), PA.Seg(10.5, 2.5, 14, 5, 2.2), PA.Ellipse(7.5, 12, 3.2, 2.4)));
        Icon(d, "album", PA.Or(PA.And(PA.Ring(8, 8, 2, 7.3), PA.Not(PA.Ring(8, 8, 4.4, 5.2))), PA.Circle(8, 8, 0.8)));
        Icon(d, "artist", PA.Or(PA.Circle(8, 4.8, 3.2), PA.Poly(2, 15, 3.5, 10, 12.5, 10, 14, 15)));
        Icon(d, "folder", PA.Poly(0.5, 3.5, 6, 3.5, 7.5, 5.5, 15.5, 5.5, 15.5, 14, 0.5, 14));
        Icon(d, "heart", PA.Heart(8, 8.6, 6.8));
        Icon(d, "heart_off", PA.And(PA.Heart(8, 8.6, 6.8), PA.Not(PA.Heart(8, 8.2, 4.2))));
        Icon(d, "playlist", PA.Or(PA.Box(0.5, 2.5, 10, 2), PA.Box(0.5, 6.5, 10, 2), PA.Box(0.5, 10.5, 6, 2), PA.Seg(13.5, 4.5, 13.5, 12.5, 1.6), PA.Ellipse(12, 12.8, 2, 1.6)));
        Icon(d, "queue", PA.Or(PA.Box(0.5, 2.5, 15, 2), PA.Box(0.5, 7, 15, 2), PA.Box(0.5, 11.5, 15, 2)));
        Icon(d, "plus", PA.Or(PA.Box(6.8, 1.5, 2.4, 13), PA.Box(1.5, 6.8, 13, 2.4)));
        Icon(d, "lyrics", PA.Or(PA.Box(0.5, 2, 15, 2), PA.Box(0.5, 6, 11, 2), PA.Box(0.5, 10, 15, 2), PA.Box(0.5, 14, 8, 1.6)));
        Icon(d, "eq", PA.Or(PA.Box(2.5, 1, 1.6, 14), PA.Box(7.2, 1, 1.6, 14), PA.Box(11.9, 1, 1.6, 14),
                            PA.Box(0.8, 9, 5, 3), PA.Box(5.5, 3.5, 5, 3), PA.Box(10.2, 10, 5, 3)));
        Icon(d, "refresh", PA.Or(PA.And(PA.Ring(8, 8.5, 4, 6.2), PA.Not(PA.Box(8, 0, 8, 7.5))), PA.Poly(8, 0.5, 13.5, 4, 8, 8)));
        Icon(d, "timer", PA.Or(PA.Ring(8, 9, 5, 6.6), PA.Box(7.2, 5, 1.6, 4.5), PA.Box(7.2, 8, 4, 1.6), PA.Box(5.5, 0.5, 5, 1.8)));
        Icon(d, "keyboard", PA.Or(PA.And(PA.Box(0.5, 3.5, 15, 9.5), PA.Not(PA.Box(2, 5, 12, 6.5))),
                                  PA.Box(3, 6, 2, 1.6), PA.Box(6, 6, 2, 1.6), PA.Box(9, 6, 2, 1.6), PA.Box(12, 6, 1, 1.6), PA.Box(4.5, 9, 7, 1.6)));
        Icon(d, "shuffle", PA.Or(PA.Seg(1, 4.5, 5, 4.5, 2), PA.Seg(5, 4.5, 10, 11.5, 2), PA.Seg(10, 11.5, 12, 11.5, 2),
                                 PA.Seg(1, 11.5, 5, 11.5, 2), PA.Seg(5, 11.5, 10, 4.5, 2), PA.Seg(10, 4.5, 12, 4.5, 2),
                                 PA.Poly(11, 1, 15.5, 4.5, 11, 8), PA.Poly(11, 8, 15.5, 11.5, 11, 15)));
        Icon(d, "prev", PA.Or(PA.Poly(14.5, 2, 4.5, 8, 14.5, 14), PA.Box(1.5, 2, 3, 12)));
        Icon(d, "play", PA.Poly(3.5, 1.5, 14.5, 8, 3.5, 14.5));
        Icon(d, "pause", PA.Or(PA.Box(2.5, 2, 4, 12), PA.Box(9.5, 2, 4, 12)));
        Icon(d, "next", PA.Or(PA.Poly(1.5, 2, 11.5, 8, 1.5, 14), PA.Box(11.5, 2, 3, 12)));
        Mask rep = PA.Or(PA.Seg(3.5, 5, 10.5, 5, 2), PA.Seg(3.5, 5, 3.5, 9, 2), PA.Poly(10, 1.5, 14, 5, 10, 8.5),
                         PA.Seg(5.5, 11.5, 12.5, 11.5, 2), PA.Seg(12.5, 7.5, 12.5, 11.5, 2), PA.Poly(6, 8, 2, 11.5, 6, 15));
        Icon(d, "repeat", rep);
        Icon(d, "repeat1", PA.Or(rep, PA.Box(7.4, 6.5, 1.6, 4)));
        Icon(d, "left", PA.Poly(11, 2, 4, 8, 11, 14));
        Icon(d, "right", PA.Poly(5, 2, 12, 8, 5, 14));
        Icon(d, "storage", PA.Or(PA.And(PA.Box(1.5, 2, 13, 12), PA.Not(PA.Box(3, 3.5, 10, 9))), PA.Box(4.5, 5, 7, 1.6), PA.Box(4.5, 8, 7, 1.6)));
        Icon(d, "info", PA.Or(PA.And(PA.Circle(8, 8, 7), PA.Not(PA.Circle(8, 8, 5.4))), PA.Box(7.2, 7, 1.6, 5), PA.Box(7.2, 4, 1.6, 1.6)));

        // ---------------- pixel headings (white, scale 2) ----------------
        string[][] heads = {
            new string[] { "h_home", "ONYX Music" }, new string[] { "h_now", "Now Playing" }, new string[] { "h_library", "Thư viện" },
            new string[] { "h_songs", "Tất cả bài hát" }, new string[] { "h_albums", "Album" }, new string[] { "h_artists", "Nghệ sĩ" },
            new string[] { "h_folders", "Thư mục" }, new string[] { "h_favs", "Yêu thích" }, new string[] { "h_queue", "Hàng đợi" },
            new string[] { "h_visual", "Visualizer" }, new string[] { "h_settings", "Cài đặt" }, new string[] { "h_search", "Tìm kiếm" },
            new string[] { "h_recent", "Nghe gần đây" }, new string[] { "h_keys", "Phím tắt" }, new string[] { "h_about", "ONYX Pixel Edition" },
        };
        foreach (string[] h in heads) PA.Text(h[1], "Verdana", 13, true, TX, 0, 16).Save(Path.Combine(d, h[0] + ".png"), 2);

        // ---------------- banner logo "ONYX" (magenta, with pixel hills) ----------------
        Cv word = PA.Text("ONYX", "Verdana", 13, true, MG, -1, -1);
        Cv logo = new Cv(word.W + 2 * 26, Math.Max(word.H, 12));
        int by = logo.H - 1;
        logo.Rect(0, by - 2, 18, 3, MG); logo.Rect(4, by - 4, 10, 2, MG); logo.Rect(7, by - 6, 4, 2, MG);
        logo.Blit(word, 26, (logo.H - word.H) / 2);
        int rx = 26 + word.W + 8;
        logo.Rect(rx, by - 2, 18, 3, MG); logo.Rect(rx + 4, by - 4, 10, 2, MG); logo.Rect(rx + 7, by - 6, 4, 2, MG);
        logo.Save(Path.Combine(d, "logo_banner.png"), 3);

        // ---------------- placeholder cover ----------------
        Cv nc = new Cv(32, 32);
        nc.Rect(0, 0, 32, 32, SF);
        nc.ShapeO(PA.Or(PA.Seg(19, 7, 19, 21, 2.6), PA.Seg(19, 7.5, 24, 10.5, 2.8), PA.Ellipse(15.5, 21.5, 4.6, 3.6)), PU, Color.Transparent);
        nc.Save(Path.Combine(d, "o_nocover.png"), 8);       // 256
        nc.Save(Path.Combine(d, "o_nocover_t.png"), 2);     // 64

        // ---------------- app icon (114) + hub icons (72) ----------------
        Cv ic = AppIcon();
        if (iconPath != null) ic.Save(iconPath, 3);
        if (hubDir != null)
        {
            Directory.CreateDirectory(hubDir);
            ic.Save(Path.Combine(hubDir, "ic_hub.png"), 2);           // 76 -> fine for Hub
            Cv item = new Cv(24, 24);
            item.Shape(PA.RRect(0.5, 0.5, 23, 23, 4), PA.C("#2A1450"), MG);
            item.ShapeO(PA.Or(PA.Seg(14, 5, 14, 15.5, 2), PA.Seg(14, 5.5, 18, 8, 2.2), PA.Ellipse(11, 16, 3.2, 2.5)), W, Color.Transparent);
            item.Save(Path.Combine(hubDir, "ic_hub_item.png"), 3);    // 72
        }
    }

    static Cv AppIcon()
    {
        Cv c = new Cv(38, 38);
        // purple -> magenta vertical gradient rounded square with a magenta rim
        Mask body = PA.RRect(0.5, 0.5, 37, 37, 7);
        for (int y = 0; y < 38; y++)
        {
            double k = y / 37.0;
            Color row = Color.FromArgb(255, (int)(0x3A + (0x9B - 0x3A) * k), (int)(0x14 + (0x1C - 0x14) * k), (int)(0x8C + (0xC8 - 0x8C) * k));
            for (int x = 0; x < 38; x++) if (body(x + 0.5, y + 0.5)) c.Set(x, y, row);
        }
        c.Shape(body, Color.Transparent, MG);
        // white pixel double note
        c.ShapeO(PA.Or(PA.Seg(15, 10, 15, 25, 3), PA.Seg(27, 8, 27, 23, 3), PA.Seg(15, 10, 27, 7.5, 4.5)), W, Color.Transparent);
        c.ShapeO(PA.Ellipse(11.5, 25.5, 4.5, 3.5), W, Color.Transparent);
        c.ShapeO(PA.Ellipse(23.5, 23.5, 4.5, 3.5), W, Color.Transparent);
        // sparkles
        c.Rect(6, 5, 1, 3, CY); c.Rect(5, 6, 3, 1, CY);
        c.Rect(31, 30, 1, 3, CY); c.Rect(30, 31, 3, 1, CY);
        return c;
    }
}
