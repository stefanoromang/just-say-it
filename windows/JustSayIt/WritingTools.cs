// Just Say It – Stefano Roman Gunness · MIT License
using System.Text.RegularExpressions;
namespace JustSayIt;

public static class WritingTools
{
    public static readonly string[] Actions = { "Clean spacing", "Straighten quotes", "Join lines", "Bullet list", "Numbered list", "Task checklist", "Remove repeated lines", "Remove timestamps" };
    public static string Apply(int action, string text)
    {
        var lines = text.Replace("\r\n", "\n").Replace('\r', '\n').Split('\n');
        switch (action)
        {
            case 0: return string.Join("\n", lines.Select(l => Regex.Replace(l, "[ \\t]+", " ").Trim())).Trim();
            case 1: return text.Replace('“', '"').Replace('”', '"').Replace('‘', '\'').Replace('’', '\'');
            case 2: return string.Join(" ", lines.Select(l => l.Trim()).Where(l => l.Length > 0));
            case 3: case 4: case 5:
                return string.Join("\n", lines.Select(l => Regex.Replace(l.Trim(), @"^(?:[-*•]\s+(?:\[[ xX]\]\s*)?|\d+[.)]\s+)", "")).Where(l => l.Length > 0)
                    .Select((l, i) => (action == 4 ? $"{i + 1}. " : action == 5 ? "- [ ] " : "- ") + l));
            case 6:
                var result = new List<string>();
                foreach (var line in lines) if (result.Count == 0 || result[^1] != line) result.Add(line);
                return string.Join("\n", result);
            case 7: return string.Join("\n", lines.Select(l => Regex.Replace(l, @"^\s*(?:\[(?:\d{1,2}:)?\d{1,2}:\d{2}(?:[.,]\d+)?\]|(?:\d{1,2}:)?\d{1,2}:\d{2}(?:[.,]\d+)?)\s+", "")));
            default: return text;
        }
    }
    public static int Count(string text, string query, bool matchCase) => query.Length == 0 ? 0 : Regex.Matches(text, Regex.Escape(query), matchCase ? RegexOptions.None : RegexOptions.IgnoreCase).Count;
    public static string Replace(string text, string query, string replacement, bool matchCase) => query.Length == 0 ? text : Regex.Replace(text, Regex.Escape(query), _ => replacement, matchCase ? RegexOptions.None : RegexOptions.IgnoreCase);
}
