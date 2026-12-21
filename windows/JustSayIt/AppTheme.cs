// Just Say It – Stefano Roman Gunness · MIT License
using Microsoft.Win32;

namespace JustSayIt;

public static class AppTheme
{
    // Same colors as the Mac app: near-white canvas, white cards, dark ink; charcoal in dark mode.
    public static Color Foreground => Hex(Dark ? "#EEF1F4" : "#16202B");
    public static Color Muted => Hex(Dark ? "#AEB7C2" : "#55606E");
    public static Color Canvas => Hex(Dark ? "#12161B" : "#F6F7F9");
    public static Color Surface => Hex(Dark ? "#1C2229" : "#FFFFFF");
    public static Color Edge => Hex(Dark ? "#3A444F" : "#D5DAE1");
    public static Color AccentInk => Hex((Dark ? AppearanceOptions.DarkAccents : AppearanceOptions.Accents)[Array.IndexOf(AppearanceOptions.Palettes, AppearanceOptions.Palette(Store.Shared.Prefs.Palette))]);
    static Color Hex(string value) => ColorTranslator.FromHtml(value);
    public static Color Accent => ColorTranslator.FromHtml(AppearanceOptions.Accents[Array.IndexOf(AppearanceOptions.Palettes, AppearanceOptions.Palette(Store.Shared.Prefs.Palette))]);
    public static bool Dark
    {
        get
        {
            if (Store.Shared.Prefs.Appearance == "dark") return true;
            if (Store.Shared.Prefs.Appearance == "light") return false;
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
            c.BackColor = c is TextBoxBase ? Hex(dark ? "#161B21" : "#FFFFFF") : c is ListControl or ListView or GroupBox ? surface : background;
            c.ForeColor = foreground;
            if (c is Button b)
            {
                b.FlatStyle = FlatStyle.Flat; b.FlatAppearance.BorderSize = 1;
                b.FlatAppearance.BorderColor = Edge; b.BackColor = surface; b.ForeColor = foreground;
                b.FlatAppearance.MouseOverBackColor = Hex(dark ? "#262E37" : "#EEF1F4");
                if (b.Tag as string is "primary" or "danger")
                {
                    // The main button is always the solid green, whatever accent is chosen for text.
                    b.BackColor = b.Tag as string == "danger" ? Color.Firebrick : Hex("#0B7A5C");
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
