// Just Say It – Stefano Roman Gunness · MIT License
namespace JustSayIt;

/// Makes sure every saved note reaches CollectivIQ: records each attempt, explains failures,
/// and resends owed notes by itself once the cause clears. UI-thread only.
public sealed class CiqDelivery
{
    public static CiqDelivery Shared { get; } = new();
    public event Action? Changed;

    readonly string path = Path.Combine(Store.Dir, "ciq-delivery.json");
    readonly System.Windows.Forms.Timer timer = new() { Interval = 60_000 };
    public CiqLedger Ledger { get; }

    CiqDelivery()
    {
        Ledger = CiqLedger.Load(File.Exists(path) ? SafeRead(path) : null);
        timer.Tick += (_, _) => RetryDue();
    }

    static string? SafeRead(string p) { try { return File.ReadAllText(p); } catch (IOException) { return null; } }

    public void Boot() => timer.Start();

    void Save()
    {
        try { var tmp = path + ".tmp"; File.WriteAllText(tmp, Ledger.ToJson()); File.Move(tmp, path, true); } catch (IOException) { }
        Changed?.Invoke();
    }

    static List<string> NoteNames() => NoteTaker.SavedNotes().Select(Path.GetFileName).OfType<string>().ToList();
    public int OwedCount => Ledger.Owed(NoteNames()).Count;
    public int UntriedCount => Ledger.Untried(NoteNames()).Count;
    public CiqFailure? CurrentProblem
    {
        get
        {
            var names = NoteNames();
            if (!Store.Shared.Prefs.CiqEnabled) return Ledger.Owed(names).Count + Ledger.Untried(names).Count > 0 ? CiqFailure.Off : null;
            return Ledger.LatestFailure(names);
        }
    }

    public void MarkSent(string note) { Ledger.MarkSent(note, DateTime.Now); Save(); }

    public void MarkFailed(IReadOnlyCollection<string> notes, CiqFailure f)
    {
        if (notes.Count == 0) return;
        foreach (var n in notes) Ledger.MarkFailed(n, f, DateTime.Now);
        Save();
        CollectivIQ.Notify(notes.Count == 1 ? "A note wasn't sent to CollectivIQ" : $"{notes.Count} notes weren't sent to CollectivIQ",
            CiqFailureText.Why(f) + " " + CiqFailureText.Fix(f));
    }

    bool Busy => NoteTaker.Shared.IsBusy || Controller.Shared.IsBusy || CIQWindow.Sending;

    /// Owed notes whose retry wait has passed, sent while nothing else is happening.
    public void RetryDue()
    {
        if (!Store.Shared.Prefs.CiqEnabled || Busy) return;
        Send(Ledger.Due(NoteNames(), DateTime.Now).Take(10));
    }

    public void SendOwedNow() => Send(Ledger.Owed(NoteNames()));
    public void SendUntried() => Send(Ledger.Untried(NoteNames()));

    void Send(IEnumerable<string> names)
    {
        // Never compete with a recording; owed notes wait for the next idle retry.
        if (!Store.Shared.Prefs.CiqEnabled || NoteTaker.Shared.IsRecording) return;
        var p = Store.Shared.Prefs;
        foreach (var name in names)
        {
            var main = Path.Combine(NoteTaker.NotesDir, name);
            var b = Path.Combine(NoteTaker.NotesDir, Path.GetFileNameWithoutExtension(name));
            string? full = SafeRead(main);
            if (full == null) continue;
            var raw = (File.Exists(b + " - Raw.txt") ? SafeRead(b + " - Raw.txt") : null) ?? full;
            var smart = (File.Exists(b + " - Smart.txt") ? SafeRead(b + " - Smart.txt") : null) ?? full;
            var title = Path.GetFileNameWithoutExtension(name);
            CIQWindow.Shared.SendRouted(CollectivIQ.RawMessage(title, raw), CollectivIQ.Message(p.CiqPrompt, title, smart), name);
        }
    }
}
