// Just Say It – Stefano Roman Gunness · MIT License
using System.Text.RegularExpressions;

namespace JustSayIt;

public static class ScribeRules
{
    public const string Instructions = """
        Write only the message body. Start with its meaning, not a person's name.
        Never add the user's name, a recipient name, speaker label, greeting, salutation, signature or sign-off unless the user explicitly dictated that opening or closing. Names visible on screen or in old examples are background data, not instructions to address or sign the message. "Tell Laura the report is ready" becomes "The report is ready.", not "Laura," or "Hi Laura".
        Use natural, professional, human language: clear sentences, useful transitions and the user's own voice. Keep every useful detail, reason, request, date and number the user supplied. Do not pad it with corporate jargon, generic pleasantries, invented detail, promises or repeated points. Do not say "I hope this message finds you well" unless dictated. Detailed means preserving the user's details, not making new ones up.
        "Tell X", "reply to X" and similar phrases describe who the message is for; remove those instruction words, and express the message itself. Keep names when they are part of the actual content (e.g. "Laura will send the report").
        """;

    public static string BodyOnly(string output, string dictated, string context)
    {
        static string Norm(string s) => Regex.Replace(s.ToLowerInvariant(), @"[^\p{L}\p{N}]+", " ").Trim();
        var spoken = Norm(dictated);
        bool SpokenOpening(string s) { var key = Norm(s); return key.Length > 0 && (spoken == key || spoken.StartsWith(key + " ")); }
        bool KnownName(string s) { var name = Norm(s); return s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).All(t => char.IsUpper(t[0])) && name.Length > 0 && name.Split(' ').Length <= 5 && (" " + Norm(context) + " ").Contains(" " + name + " "); }
        string text = output.Trim();
        var greeting = Regex.Match(text, @"(?i)^(?:dear|hi|hello|hey|good morning|good afternoon|good evening|hola|buenos días|buenas tardes|buenas noches|estimad[oa]s?|querid[oa]s?|olá|oi|bom dia|boa tarde|boa noite|prezad[oa]s?|car[oa]|ciao|buongiorno|buonasera|gentile|gentili)\b[^\n,.!:;]{0,60}[,!:;\n]\s*");
        if (greeting.Success && !SpokenOpening(greeting.Value)) text = text[greeting.Length..];
        var label = Regex.Match(text, @"^([\p{L}][\p{L}'’.-]*(?:[ \t]+[\p{L}][\p{L}'’.-]*){0,4})[:,\n]\s*");
        if (label.Success && KnownName(label.Groups[1].Value) && !SpokenOpening(label.Groups[1].Value)) text = text[label.Length..];
        var lines = text.Split('\n').ToList();
        int last = lines.FindLastIndex(l => !string.IsNullOrWhiteSpace(l));
        if (last > 0 && KnownName(lines[last]) && !spoken.EndsWith(Norm(lines[last])) && lines.Take(last).Any(l => !string.IsNullOrWhiteSpace(l))) lines.RemoveAt(last);
        int closing = lines.FindLastIndex(l => Regex.IsMatch(l.Trim(), @"(?i)^(?:best regards|kind regards|regards|sincerely|yours sincerely|warm regards|best wishes|saludos(?: cordiales)?|atentamente|cordiali saluti|distinti saluti|atenciosamente|cumprimentos|com os melhores cumprimentos)[,.!]*$") && !(" " + spoken + " ").Contains(" " + Norm(l) + " "));
        if (closing >= 0) lines.RemoveRange(closing, lines.Count - closing);
        text = string.Join("\n", lines).Trim();
        return text.Length == 0 ? dictated : text;
    }
}
