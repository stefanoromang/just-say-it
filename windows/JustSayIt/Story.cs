// Just Say It – Stefano Roman Gunness · MIT License
namespace JustSayIt;

/// The founder story, embedded from the same assets/story.txt the README is checked against.
public sealed record Story(string Title, string Subtitle, string CallToAction, Story.Step[] Steps)
{
    public sealed record Step(string Number, string Headline, string Body, string Tagline);

    /// Line 1 title, line 2 subtitle, then "n|headline|body|tagline" steps, last line call to action.
    public static Story? Parse(string text)
    {
        var lines = text.Replace("\r", "").Split('\n').Select(l => l.Trim()).Where(l => l.Length > 0).ToArray();
        if (lines.Length < 4) return null;
        var steps = lines[2..^1].Select(l => l.Split('|')).Where(f => f.Length == 4).Select(f => new Step(f[0], f[1], f[2], f[3])).ToArray();
        return steps.Length == lines.Length - 3 ? new Story(lines[0], lines[1], lines[^1], steps) : null;
    }

    public static Story? Bundled()
    {
        using var s = typeof(Story).Assembly.GetManifestResourceStream("JustSayIt.story.txt");
        return s == null ? null : Parse(new StreamReader(s).ReadToEnd());
    }
}
