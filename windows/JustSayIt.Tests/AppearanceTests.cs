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
        var p = JsonSerializer.Deserialize<Prefs>(JsonSerializer.Serialize(new Prefs { Palette = name, Appearance = "dark" }))!;
        Store.Repair(p);
        Assert.Equal(name, p.Palette); Assert.Equal("dark", p.Appearance);
    }

    [Fact]
    public void InvalidValuesKeepUsableDefaults()
    {
        var p = new Prefs { Palette = "invalid", Appearance = "invalid" };
        Store.Repair(p); Assert.Equal("violet", p.Palette); Assert.Equal("system", p.Appearance);
        Assert.Equal(5, AppearanceOptions.Accents.Length);
        Assert.Equal(AppearanceOptions.Accents.Length, AppearanceOptions.DarkAccents.Length);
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
            Assert.True((Luminance(color) + 0.05) / (Luminance("#1B263B") + 0.05) >= 4.5, color);
    }
}
