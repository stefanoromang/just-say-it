using JustSayIt;

public class OllamaAddressTests
{
    [Theory]
    [InlineData("http://localhost:11434", true)]
    [InlineData(" http://127.0.0.1:11434/ ", true)]
    [InlineData("http://[::1]:11434", true)]
    [InlineData("https://ollama.example.com", false)]
    [InlineData("http://192.168.1.20:11434", false)]
    [InlineData("http://localhost.example.com:11434", false)]
    [InlineData("http://user:pass@localhost:11434", false)]
    [InlineData("file:///C:/ollama", false)]
    [InlineData("", false)]
    public void OnlyThisComputerIsAllowed(string url, bool expected) => Assert.Equal(expected, Prefs.IsLocalOllama(url));

    [Fact]
    public void RemoteSavedAddressIsRepaired()
    {
        var p = new Prefs { OllamaUrl = "https://ollama.example.com" };
        Store.Repair(p);
        Assert.Equal("http://localhost:11434", p.OllamaUrl);
    }
}
