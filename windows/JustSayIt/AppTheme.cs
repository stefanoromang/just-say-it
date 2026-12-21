// Just Say It – Stefano Roman Gunness · MIT License
using Microsoft.Win32;

namespace JustSayIt;

public static class AppTheme
{
    // Same colors as the Mac app. Each role has four values: Light, Dark, SR Mode Light, SR Mode Dark.
    static bool SR => AppearanceOptions.IsSR(Store.Shared.Prefs.Appearance);
    static Color Pick(string light, string dark, string srLight, string srDark) => Hex(SR ? (Dark ? srDark : srLight) : (Dark ? dark : light));
    public static Color Foreground => Pick("#16202B", "#EEF1F4", "#0A2230", "#F2F5FF");
    public static Color Muted => Pick("#55606E", "#AEB7C2", "#4A6170", "#A9B1C6");
    public static Color Canvas => Pick("#F6F7F9", "#12161B", "#EEF6F9", "#000000");
    public static Color Surface => Pick("#FFFFFF", "#1C2229", "#FFFFFF", "#0A0B10");
    public static Color Editor => Pick("#FFFFFF", "#161B21", "#FFFFFF", "#12141C");
    public static Color Edge => Pick("#D5DAE1", "#3A444F", "#C5D6DE", "#3A3F52");
    public static Color Hover => Pick("#EEF1F4", "#262E37", "#E3EEF3", "#1A1D28");
    /// Solid fill of the main button; white text sits on it in every look. Green, or red in SR Mode.
    public static Color MainFill => Pick("#0B7A5C", "#0B7A5C", "#C8000F", "#D40F18");
    /// The second color of SR Mode: blue in light, yellow in dark.
    public static Color Second => Pick("#0E6B74", "#7ACFD9", "#1447E6", "#FFF200");
    static Color PaletteInk => Hex((Dark ? AppearanceOptions.DarkAccents : AppearanceOptions.Accents)[Array.IndexOf(AppearanceOptions.Palettes, AppearanceOptions.Palette(Store.Shared.Prefs.Palette))]);
    /// Accent text and links: the chosen palette, or SR Mode's red.
    public static Color AccentInk => SR ? Hex(Dark ? "#FF5C5C" : "#B8000F") : PaletteInk;
    static Color Hex(string value) => ColorTranslator.FromHtml(value);
    public static Color Accent => SR ? MainFill : ColorTranslator.FromHtml(AppearanceOptions.Accents[Array.IndexOf(AppearanceOptions.Palettes, AppearanceOptions.Palette(Store.Shared.Prefs.Palette))]);
    public static bool Dark
    {
        get
        {
            if (Store.Shared.Prefs.Appearance is "dark" or "srDark") return true;
            if (Store.Shared.Prefs.Appearance is "light" or "srLight") return false;
            try { using var key = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"); return key?.GetValue("AppsUseLightTheme") is int n && n == 0; }
            catch { return false; }
        }
    }
    public static void Apply(Control root)
    {
        if (SystemInformation.HighContrast) return; // Respect the operating system's accessibility colors.
        var dark = Dark;
        var background = Canvas;
        var surface = Surface;
        var foreground = Foreground;
        void Paint(Control c)
        {
            if (c is Microsoft.Web.WebView2.WinForms.WebView2) return;
            c.BackColor = c is TextBoxBase ? Editor : c is ListControl or ListView or GroupBox ? surface : background;
            c.ForeColor = foreground;
            if (c is Button b)
            {
                b.FlatStyle = FlatStyle.Flat; b.FlatAppearance.BorderSize = 1;
                b.FlatAppearance.BorderColor = Edge; b.BackColor = surface; b.ForeColor = foreground;
                b.FlatAppearance.MouseOverBackColor = Hover;
                if (b.Tag as string is "primary" or "danger")
                {
                    // The main button is always the solid green, whatever accent is chosen for text.
                    b.BackColor = b.Tag as string == "danger" ? Color.Firebrick : MainFill;
                    b.ForeColor = Color.White; b.FlatAppearance.BorderColor = b.BackColor;
                    b.FlatAppearance.MouseOverBackColor = ControlPaint.Dark(b.BackColor);
                }
            }
            if (c is LinkLabel l) { l.LinkColor = AccentInk; l.VisitedLinkColor = l.LinkColor; }
            if (c is Label label)
            {
                if (label.Tag as string == "muted") label.ForeColor = Muted;
                if (label.Tag as string == "accent") label.ForeColor = AccentInk;
            }
            foreach (Control child in c.Controls) Paint(child);
        }
        Paint(root);
        root.Invalidate(true);
    }

    public static void AddBrandHeader(Control root, string subtitle)
    {
        var header = new Panel { Dock = DockStyle.Top, Height = 88, Padding = new Padding(18, 12, 18, 10) };
        var mark = new PictureBox { Dock = DockStyle.Left, Width = 60, SizeMode = PictureBoxSizeMode.Zoom, Image = Program.AppIcon.ToBitmap() };
        mark.Disposed += (_, _) => mark.Image?.Dispose();
        var words = new Panel { Dock = DockStyle.Fill, Padding = new Padding(16, 4, 0, 0) };
        var name = new Label { Text = "Just Say It", Dock = DockStyle.Top, Height = 28, Font = new Font("Segoe UI Semibold", 15f) };
        name.Disposed += (_, _) => name.Font.Dispose();
        words.Controls.Add(new Label { Text = subtitle, Dock = DockStyle.Fill });
        words.Controls.Add(name); header.Controls.Add(words); header.Controls.Add(mark);
        header.Paint += (_, e) => {
            if (SystemInformation.HighContrast) return;
            using var brush = new SolidBrush(Edge);
            e.Graphics.FillRectangle(brush, 0, header.Height - 1, header.Width, 1);
        };
        root.Controls.Add(header); header.BringToFront();
    }
}
