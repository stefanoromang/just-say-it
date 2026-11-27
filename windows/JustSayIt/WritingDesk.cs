// Just Say It – Stefano Roman Gunness · MIT License
namespace JustSayIt;

public sealed class WritingDesk : TabPage
{
    readonly TextBox text = new() { Multiline = true, ScrollBars = ScrollBars.Vertical, Dock = DockStyle.Fill, AcceptsReturn = true, AccessibleName = "Writing desk text" };
    readonly TextBox find = new() { PlaceholderText = "Find literal text", Width = 220, AccessibleName = "Find literal text" };
    readonly TextBox replacement = new() { PlaceholderText = "Replace with", Width = 220, AccessibleName = "Replace with" };
    readonly CheckBox matchCase = new() { Text = "Match case", AutoSize = true };
    readonly Label status = new() { AutoSize = true, Text = "Private scratchpad · export before quitting · nothing saved or sent automatically", Padding = new Padding(8) };
    readonly Label count = new() { AutoSize = true, Padding = new Padding(8) };
    readonly Button undo = new() { Text = "Undo tool action", AutoSize = true, Enabled = false };
    string? previous;

    public WritingDesk() : base("Writing Desk")
    {
        var top = new FlowLayoutPanel { AutoSize = true, Dock = DockStyle.Top, Padding = new Padding(12) };
        Add(top, "Import text…", Import); Add(top, "Export .txt…", Export);
        Add(top, "Copy plain text", () => Inserter.SetClipboard(text.Text));
        undo.Click += (_, _) => { if (previous != null) { text.Text = previous; previous = null; undo.Enabled = false; } }; top.Controls.Add(undo);
        var size = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList, Width = 100 };
        size.Items.AddRange(new object[] { "Small", "Comfortable", "Large" });
        size.SelectedIndex = Array.IndexOf(new[] { 14, 17, 20 }, Store.Shared.Prefs.ReadingSize);
        if (size.SelectedIndex < 0) size.SelectedIndex = 1;
        Font? readingFont = null;
        void ResizeText()
        {
            var old = readingFont; readingFont = new Font("Segoe UI", new[] { 10.5f, 12.75f, 15f }[size.SelectedIndex]); text.Font = readingFont; old?.Dispose();
        }
        size.SelectedIndexChanged += (_, _) => { Store.Shared.Prefs.ReadingSize = new[] { 14, 17, 20 }[size.SelectedIndex]; Store.Shared.Save(); ResizeText(); };
        top.Controls.Add(new Label { Text = "Reading size", AutoSize = true, Padding = new Padding(8) }); top.Controls.Add(size); ResizeText();
        Disposed += (_, _) => readingFont?.Dispose();
        var bottom = new FlowLayoutPanel { AutoSize = true, Dock = DockStyle.Bottom, Padding = new Padding(12), FlowDirection = FlowDirection.TopDown, WrapContents = false };
        var search = new FlowLayoutPanel { AutoSize = true }; search.Controls.AddRange(new Control[] { find, replacement, matchCase });
        Add(search, "Replace all", () => Change(WritingTools.Replace(text.Text, find.Text, replacement.Text, matchCase.Checked)));
        bottom.Controls.Add(search);
        var tools = new FlowLayoutPanel { AutoSize = true, MaximumSize = new Size(820, 0) };
        for (int i = 0; i < WritingTools.Actions.Length; i++) { int action = i; Add(tools, WritingTools.Actions[i], () => Change(WritingTools.Apply(action, text.Text))); }
        bottom.Controls.Add(tools); bottom.Controls.Add(count); bottom.Controls.Add(status);
        text.TextChanged += (_, _) => Counts(); find.TextChanged += (_, _) => Counts(); matchCase.CheckedChanged += (_, _) => Counts();
        Controls.Add(text); Controls.Add(bottom); Controls.Add(top); Counts();
    }
    static void Add(FlowLayoutPanel panel, string name, Action action)
    {
        var button = new Button { Text = name, AutoSize = true }; button.Click += (_, _) => action(); panel.Controls.Add(button);
    }
    void Counts() => count.Text = $"{text.Text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Length} words · {text.TextLength} characters · {WritingTools.Count(text.Text, find.Text, matchCase.Checked)} matches";
    void Change(string next) { if (next == text.Text) return; previous = text.Text; text.Text = next; undo.Enabled = true; status.Text = "Changed locally · Undo available"; }
    void Import()
    {
        using var dialog = new OpenFileDialog { Filter = "Text files|*.txt;*.md;*.vtt;*.srt|All files|*.*" };
        if (dialog.ShowDialog() != DialogResult.OK) return;
        try { if (new FileInfo(dialog.FileName).Length > 2_000_000) throw new IOException("Maximum import size is 2 MB."); Change(File.ReadAllText(dialog.FileName, new System.Text.UTF8Encoding(false, true))); status.Text = "Imported; original file unchanged."; }
        catch (Exception e) { status.Text = "Import failed: " + e.Message; }
    }
    void Export()
    {
        using var dialog = new SaveFileDialog { FileName = "Just Say It draft.txt", Filter = "Text file|*.txt" };
        if (dialog.ShowDialog() != DialogResult.OK) return;
        var temporary = dialog.FileName + "." + Guid.NewGuid().ToString("N") + ".tmp";
        try
        {
            File.WriteAllText(temporary, text.Text, new System.Text.UTF8Encoding(false, true));
            File.Move(temporary, dialog.FileName, overwrite: true);
            status.Text = "Text exported.";
        }
        catch (Exception e) { status.Text = "Export failed: " + e.Message; }
        finally { try { File.Delete(temporary); } catch (IOException) { } catch (UnauthorizedAccessException) { } }
    }
}
