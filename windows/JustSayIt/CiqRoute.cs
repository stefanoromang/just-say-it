// Just Say It for Windows – created by Stefano Roman Gunness
// MIT License · https://github.com/stefanoromang/just-say-it

namespace JustSayIt;

/// The CollectivIQ sending rule (kept separate so it can be unit-tested).
public static class CiqRoute
{
    /// Where a message goes: a new CIQ chat, a DDR's direct-message chat, or decided by the sending
    /// rule once CollectivIQ is open (Auto).
    public record Destination(string? Ddr, bool Auto = false)
    {
        public static readonly Destination Chat = new((string?)null);
        public static readonly Destination Routed = new((string?)null, true);
    }

    /// Models that answer in CIQ Chat when the notes go there.
    public static readonly string[] ChatModels = { "Gemini", "Nemotron" };

    /// Every note goes to the Notetaker DDR, raw, exactly as heard. There is no fallback:
    /// without that DDR the note waits (and says why) instead of going somewhere else.
    public sealed record Route(string? Name)
    {
        public static Route? Parse(string r)
        {
            if (r == "route:missing") return new((string?)null);
            if (r.StartsWith("route:notetaker:")) return new(r["route:notetaker:".Length..]);
            return null;
        }
        public bool Missing => Name == null;
        public string Label => Name == null ? "nothing: no Notetaker DDR was found" : $"the raw transcript to your {Name} DDR";
    }

    /// The DDR name to look for; an empty setting means "Notetaker".
    public static string NotetakerName(string? setting) => string.IsNullOrWhiteSpace(setting) ? "Notetaker" : setting.Trim();
}
