// Just Say It – Stefano Roman Gunness · MIT License
using System.Text.Json;
using System.Text.Json.Serialization;

namespace JustSayIt;

/// Why a note did not reach CollectivIQ, in words a person can act on. Same wording as the Mac app.
public enum CiqFailure { Off, SignedOut, Offline, NoResponse, CouldNotStart, NoNotetaker }

public static class CiqFailureText
{
    public static string Why(CiqFailure f) => f switch
    {
        CiqFailure.Off => "Sending to CollectivIQ is turned off.",
        CiqFailure.SignedOut => "You're signed out of CollectivIQ.",
        CiqFailure.Offline => "CollectivIQ couldn't be reached. You may be offline.",
        CiqFailure.NoResponse => "CollectivIQ didn't respond in time.",
        CiqFailure.NoNotetaker => "No Notetaker DDR was found in your CollectivIQ account.",
        _ => "The CollectivIQ window couldn't start (Microsoft Edge WebView2 may be missing).",
    };

    public static string Fix(CiqFailure f) => f switch
    {
        CiqFailure.Off => "Turn on \u201CSend every note to CollectivIQ automatically\u201D in the Note Taker tab's CollectivIQ settings.",
        CiqFailure.SignedOut => "Click \u201CSign in to CollectivIQ\u201D and sign in, then click \u201CSend waiting notes now\u201D. Otherwise Just Say It retries by itself within 15 minutes.",
        CiqFailure.Offline => "Check your internet connection. Just Say It retries by itself every few minutes.",
        CiqFailure.NoResponse => "Just Say It retries by itself. If it keeps happening, click \u201COpen CollectivIQ\u201D to check the site.",
        CiqFailure.NoNotetaker => "Create a DDR called Notetaker in CollectivIQ Direct Messages, or type your DDR's exact name in \u201CNotetaker DDR name\u201D. Then click \u201CSend waiting notes now\u201D. Notes never go anywhere else.",
        _ => "Install or repair the Microsoft Edge WebView2 Runtime, then click \u201CSend waiting notes now\u201D.",
    };

    /// Seconds before an automatic retry. Signing in needs a person, so it waits longest.
    public static double RetryAfter(CiqFailure f) => f switch
    {
        CiqFailure.Off => 0,
        CiqFailure.SignedOut or CiqFailure.NoNotetaker => 900,
        CiqFailure.CouldNotStart => 600,
        _ => 300,
    };
}

/// Remembers, per saved note file, whether CollectivIQ received it. Stored on this PC only.
public sealed class CiqLedger
{
    public sealed class Entry
    {
        /// Send was pressed in CollectivIQ.
        public DateTime? Sent { get; set; }
        /// The message was seen in the Notetaker DDR conversation, so the local copy can go.
        public DateTime? Confirmed { get; set; }
        /// Sent but never seen in the conversation; not resent automatically.
        public DateTime? Unverified { get; set; }
        [JsonConverter(typeof(JsonStringEnumConverter))] public CiqFailure? Failure { get; set; }
        public DateTime? FailedAt { get; set; }
    }

    public Dictionary<string, Entry> Entries { get; set; } = new();

    public static CiqLedger Load(string? json)
    {
        try { return (json == null ? null : JsonSerializer.Deserialize<CiqLedger>(json)) is { Entries: not null } l ? l : new(); }
        catch (JsonException) { return new(); }
    }
    public string ToJson() => JsonSerializer.Serialize(this);

    public void MarkSent(string note, DateTime at) => Entries[note] = new Entry { Sent = at, Confirmed = Entries.TryGetValue(note, out var e) ? e.Confirmed : null };
    public void MarkConfirmed(string note, DateTime at) => Entries[note] = new Entry { Sent = Entries.TryGetValue(note, out var e) && e.Sent != null ? e.Sent : at, Confirmed = at };
    public void MarkUnverified(string note, DateTime at)
    {
        if (!Entries.TryGetValue(note, out var e)) Entries[note] = e = new Entry { Sent = at };
        e.Unverified = at;
    }
    public bool IsConfirmed(string note) => Entries.TryGetValue(note, out var e) && e.Confirmed != null;
    /// Sent before saving was confirmed (older versions): checked once, and resent only if not found.
    public List<string> ToConfirm(IEnumerable<string> notes) =>
        notes.Where(n => Entries.TryGetValue(n, out var e) && e.Sent != null && e.Confirmed == null && e.Unverified == null).ToList();
    public List<string> UnverifiedNotes(IEnumerable<string> notes) =>
        notes.Where(n => Entries.TryGetValue(n, out var e) && e.Unverified != null && e.Confirmed == null).ToList();
    public void MarkFailed(string note, CiqFailure f, DateTime at)
    {
        if (Entries.TryGetValue(note, out var e) && e.Sent != null) return;
        Entries[note] = new Entry { Failure = f, FailedAt = at };
    }

    public bool IsSent(string note) => Entries.TryGetValue(note, out var e) && e.Sent != null;
    public List<string> Owed(IEnumerable<string> notes) => notes.Where(n => Entries.TryGetValue(n, out var e) && e.Sent == null).ToList();
    public List<string> Untried(IEnumerable<string> notes) => notes.Where(n => !Entries.ContainsKey(n)).ToList();

    public CiqFailure? LatestFailure(IEnumerable<string> notes) =>
        Owed(notes).Select(n => Entries[n]).OrderByDescending(e => e.FailedAt ?? DateTime.MinValue).FirstOrDefault()?.Failure;

    public List<string> Due(IEnumerable<string> notes, DateTime now) => Owed(notes).Where(n =>
    {
        var e = Entries[n];
        return e.Failure is not { } f || e.FailedAt is not { } at || (now - at).TotalSeconds >= CiqFailureText.RetryAfter(f);
    }).ToList();
}
