using JustSayIt;

public class WritingToolsTests
{
    [Theory]
    [InlineData(0, "  Hola   María  \n\tbudget  48,000  ", "Hola María\nbudget 48,000")]
    [InlineData(1, "“Olá” and ‘ciao’", "\"Olá\" and 'ciao'")]
    [InlineData(2, " First \n\nSecond  ", "First Second")]
    [InlineData(3, "1. First\n- Second", "- First\n- Second")]
    [InlineData(4, "• Uno\n\n- [x] Dos", "1. Uno\n2. Dos")]
    [InlineData(5, "- First\n2. Second", "- [ ] First\n- [ ] Second")]
    [InlineData(6, "Yes\nYes\nNo\nYes", "Yes\nNo\nYes")]
    [InlineData(7, "[01:23] María: Hola\n00:02:04.500 Stefano: Hello", "María: Hola\nStefano: Hello")]
    [InlineData(7, "The time is 01:23 and the amount is 48,000", "The time is 01:23 and the amount is 48,000")]
    public void ExplicitTools(int action, string input, string expected) => Assert.Equal(expected, WritingTools.Apply(action, input));
    [Fact]
    public void LiteralFindReplace()
    {
        Assert.Equal(2, WritingTools.Count("$1 and $1", "$1", false));
        Assert.Equal(1, WritingTools.Count("Hola hola", "hola", true));
        Assert.Equal("$2 budget", WritingTools.Replace("$1 budget", "$1", "$2", false));
        Assert.Equal("Hola", WritingTools.Replace("Hola", "", "x", false));
    }
}
