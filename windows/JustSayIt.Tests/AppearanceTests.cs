using JustSayIt;
using System.Text.Json;

public class AppearanceTests
{
    [Theory]
    [InlineData("violet")]
    [InlineData("ocean")]
    [InlineData("forest")]
    [InlineData("rose")]
    [InlineData("amber")]
    public void PaletteRoundTrip(string name)
    {
        var p = JsonSerializer.Deserialize<Prefs>(JsonSerializer.Serialize(new Prefs { Palette = name, Appearance = "dark", Look = 2 }))!;
        Store.Repair(p);
        Assert.Equal(name, p.Palette); Assert.Equal("dark", p.Appearance);
    }

    [Fact]
    public void InvalidValuesKeepUsableDefaults()
    {
        var p = new Prefs { Palette = "invalid", Appearance = "invalid" };
        Store.Repair(p); Assert.Equal("forest", p.Palette); Assert.Equal("light", p.Appearance);
        Assert.Equal(5, AppearanceOptions.Accents.Length);
        Assert.Equal(AppearanceOptions.Accents.Length, AppearanceOptions.DarkAccents.Length);
    }

    [Fact]
    public void SettingsFromBeforeTheNewLookMoveToItOnce()
    {
        var old = JsonSerializer.Deserialize<Prefs>("{\"Palette\":\"ocean\",\"Appearance\":\"dark\"}")!;
        Store.Repair(old);
        Assert.Equal("forest", old.Palette); Assert.Equal("light", old.Appearance); Assert.Equal(2, old.Look);
        old.Palette = "ocean"; old.Appearance = "dark";   // the person then picks their own
        var again = JsonSerializer.Deserialize<Prefs>(JsonSerializer.Serialize(old))!;
        Store.Repair(again);
        Assert.Equal("ocean", again.Palette); Assert.Equal("dark", again.Appearance);
    }

    [Fact]
    public void AccentTextMeetsContrastOnMidnightPanels()
    {
        static double Luminance(string hex)
        {
            var rgb = new[] { 1, 3, 5 }.Select(i => Convert.ToInt32(hex.Substring(i, 2), 16) / 255.0)
                .Select(v => v <= 0.04045 ? v / 12.92 : Math.Pow((v + 0.055) / 1.055, 2.4)).ToArray();
            return rgb[0] * 0.2126 + rgb[1] * 0.7152 + rgb[2] * 0.0722;
        }
        foreach (var color in AppearanceOptions.DarkAccents)
            Assert.True((Luminance(color) + 0.05) / (Luminance("#1C2229") + 0.05) >= 4.5, color);
        // Light look: accent text on white cards and on the canvas, and white text on the green main button.
        foreach (var color in AppearanceOptions.Accents)
            foreach (var background in new[] { "#FFFFFF", "#F6F7F9" })
                Assert.True((Luminance(background) + 0.05) / (Luminance(color) + 0.05) >= 4.5, color + " on " + background);
        foreach (var (text, background) in new[] { ("#16202B", "#F6F7F9"), ("#55606E", "#F6F7F9"), ("#55606E", "#FFFFFF"), ("#EEF1F4", "#1C2229"), ("#AEB7C2", "#1C2229"), ("#AEB7C2", "#12161B") })
            Assert.True((Math.Max(Luminance(text), Luminance(background)) + 0.05) / (Math.Min(Luminance(text), Luminance(background)) + 0.05) >= 4.5, text + " on " + background);
    }
}
