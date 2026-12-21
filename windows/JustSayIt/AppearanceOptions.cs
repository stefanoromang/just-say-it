// Just Say It – Stefano Roman Gunness · MIT License
namespace JustSayIt;

public static class AppearanceOptions
{
    public static readonly string[] Palettes = { "violet", "ocean", "forest", "rose", "amber" };
    /// The looks: follow Windows, Light, Dark, and SR Mode (Stefano Roman's own colors) in light and dark.
    public static readonly string[] Modes = { "system", "light", "dark", "srLight", "srDark" };
    public static readonly string[] ModeLabels = { "System", "Light", "Dark", "SR Mode Light", "SR Mode Dark" };
    public static string ModeLabel(string? value) => ModeLabels[Array.IndexOf(Modes, Mode(value))];
    public static bool IsSR(string? value) => value is "srLight" or "srDark";
    // The 3.0.6 look: a bright window with one green accent ("forest"). Other palettes remain a choice.
    public static string Palette(string? value) => Palettes.Contains(value) ? value! : "forest";
    public static string Mode(string? value) => Modes.Contains(value) ? value! : "light";
    public static readonly string[] Accents = { "#6E52D4", "#146EC2", "#0B7A5C", "#B83664", "#965A0F" };
    public static readonly string[] DarkAccents = { "#B7A7FF", "#86C8FF", "#5FD9B4", "#F2A4C4", "#F2CD8A" };
}
