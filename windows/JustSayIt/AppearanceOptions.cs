// Just Say It – Stefano Roman Gunness · MIT License
namespace JustSayIt;

public static class AppearanceOptions
{
    public static readonly string[] Palettes = { "violet", "ocean", "forest", "rose", "amber" };
    public static readonly string[] Modes = { "system", "light", "dark" };
    public static string Palette(string? value) => Palettes.Contains(value) ? value! : "violet";
    public static string Mode(string? value) => Modes.Contains(value) ? value! : "system";
    public static readonly string[] Accents = { "#6E52D4", "#146EC2", "#147A57", "#B83664", "#965A0F" };
    public static readonly string[] DarkAccents = { "#B7A7FF", "#86C8FF", "#79DFBC", "#F2A4C4", "#F2CD8A" };
}
