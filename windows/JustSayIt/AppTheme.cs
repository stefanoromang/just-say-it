// Just Say It – Stefano Roman Gunness · MIT License
using Microsoft.Win32;

namespace JustSayIt;

public static class AppTheme
{
    public static Color Foreground => Hex(Dark ? "#EDF2FA" : "#202D44");
    public static Color Canvas => Hex(Dark ? "#101626" : "#EEF2F9");
    public static Color Surface => Hex(Dark ? "#1B263B" : "#FFFFFF");
    public static Color Edge => Hex(Dark ? "#65748F" : "#79869C");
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
            c.BackColor = c is TextBoxBase ? Hex(dark ? "#121D30" : "#F8FAFE") : c is ListControl or ListView or GroupBox ? surface : background;
            c.ForeColor = foreground;
            if (c is Button b)
            {
                b.FlatStyle = FlatStyle.Flat; b.FlatAppearance.BorderSize = 1;
                b.FlatAppearance.BorderColor = Edge; b.BackColor = surface; b.ForeColor = foreground;
                b.FlatAppearance.MouseOverBackColor = Hex(dark ? "#303D56" : "#E0E8F6");
                if (b.Tag as string is "primary" or "danger")
                {
                    b.BackColor = b.Tag as string == "danger" ? Color.Firebrick : Accent;
                    b.ForeColor = Color.White; b.FlatAppearance.BorderColor = b.BackColor;
                    b.FlatAppearance.MouseOverBackColor = ControlPaint.Dark(b.BackColor);
                }
            }
            if (c is LinkLabel l) { l.LinkColor = AccentInk; l.VisitedLinkColor = l.LinkColor; }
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
            using var brush = new System.Drawing.Drawing2D.LinearGradientBrush(header.ClientRectangle, Hex("#D489B9"), Hex("#74D9F1"), 0f);
            e.Graphics.FillRectangle(brush, 18, header.Height - 3, Math.Max(1, header.Width - 36), 2);
        };
        root.Controls.Add(header); header.BringToFront();
    }
}
