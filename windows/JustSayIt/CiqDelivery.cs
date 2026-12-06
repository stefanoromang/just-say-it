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
    public void MarkUnverified(string note) { Ledger.MarkUnverified(note, DateTime.Now); Save(); }
    public int UnverifiedCount => Ledger.UnverifiedNotes(NoteNames()).Count;

    /// CollectivIQ shows the note in the Notetaker DDR: it's saved there, so this PC's copies go to the Recycle Bin.
    public void MarkConfirmed(string note)
    {
        Ledger.MarkConfirmed(note, DateTime.Now); Save();
        var b = Path.Combine(NoteTaker.NotesDir, Path.GetFileNameWithoutExtension(note));
        foreach (var path in new[] { b + ".txt", b + ".md", b + " - Raw.txt", b + " - Smart.txt" })
            if (File.Exists(path))
                try { Microsoft.VisualBasic.FileIO.FileSystem.DeleteFile(path, Microsoft.VisualBasic.FileIO.UIOption.OnlyErrorDialogs, Microsoft.VisualBasic.FileIO.RecycleOption.SendToRecycleBin); } catch (Exception) { }
        Changed?.Invoke();
    }

    /// "Resend unconfirmed notes": sending again may duplicate one that is there.
    public void ResendUnverified()
    {
        var names = Ledger.UnverifiedNotes(NoteNames());
        foreach (var n in names) Ledger.Entries[n] = new CiqLedger.Entry { Failure = CiqFailure.NoResponse, FailedAt = DateTime.MinValue };
        Save(); Send(names);
    }

    public void MarkFailed(IReadOnlyCollection<string> notes, CiqFailure f)
    {
        if (notes.Count == 0) return;
        foreach (var n in notes) Ledger.MarkFailed(n, f, DateTime.Now);
        Save();
        CollectivIQ.Notify(notes.Count == 1 ? "A note wasn't sent to CollectivIQ" : $"{notes.Count} notes weren't sent to CollectivIQ",
            CiqFailureText.Why(f) + " " + CiqFailureText.Fix(f));
    }

    bool Busy => NoteTaker.Shared.IsBusy || Controller.Shared.IsBusy || CIQWindow.Sending;

    /// Owed notes whose retry wait has passed, then older notes never sent, while nothing else is happening.
    /// Every note, old or new, ends up in the Notetaker DDR.
    public void RetryDue()
    {
        if (!Store.Shared.Prefs.CiqEnabled || Busy) return;
        var names = NoteNames();
        var batch = Ledger.Due(names, DateTime.Now).Concat(Ledger.Untried(names)).Take(10).ToList();
        if (batch.Count > 0) Send(batch); else Send(Ledger.ToConfirm(names).Take(10), checkOnly: true);
    }

    public void SendOwedNow() => Send(Ledger.Owed(NoteNames()));
    public void SendUntried() => Send(Ledger.Untried(NoteNames()));

    void Send(IEnumerable<string> names, bool checkOnly = false)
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
            CIQWindow.Shared.SendToNotetaker(CollectivIQ.RawMessage(Path.GetFileNameWithoutExtension(name), raw), name, checkOnly);
        }
    }
}
