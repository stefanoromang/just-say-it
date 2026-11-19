// Just Say It – Stefano Roman Gunness · MIT License
using Microsoft.Win32;

namespace JustSayIt;

public static class AppTheme
{
    public static Color Foreground => Dark ? Color.FromArgb(234, 237, 245) : Color.FromArgb(31, 37, 51);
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
        var background = dark ? Color.FromArgb(26, 29, 38) : Color.FromArgb(247, 248, 252);
        var surface = dark ? Color.FromArgb(36, 40, 52) : Color.White;
        var foreground = dark ? Color.FromArgb(234, 237, 245) : Color.FromArgb(31, 37, 51);
        void Paint(Control c)
        {
            if (c is Microsoft.Web.WebView2.WinForms.WebView2) return;
            c.BackColor = c is TextBoxBase or ListControl or ListView ? surface : background;
            c.ForeColor = foreground;
            if (c is Button b) { b.FlatStyle = FlatStyle.Flat; b.FlatAppearance.BorderSize = 1; b.FlatAppearance.BorderColor = Accent; b.BackColor = Accent; b.ForeColor = Color.White; }
            if (c is LinkLabel l) { l.LinkColor = dark ? Color.LightSkyBlue : Accent; l.VisitedLinkColor = l.LinkColor; }
            foreach (Control child in c.Controls) Paint(child);
        }
        Paint(root);
    }
}
