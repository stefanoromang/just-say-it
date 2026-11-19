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
    }
}
