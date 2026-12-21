import AppKit
import Speech
import SwiftUI

enum Pane: String, CaseIterable, Identifiable {
    case home = "Home", desk = "Writing Desk", collectiviq = "CollectivIQ", meetings = "Meetings", notes = "Note Taker", style = "Tone & Style", dictionary = "Dictionary", snippets = "Snippets", rewrite = "AI Rewrite", history = "History", settings = "Settings"
    var id: String { rawValue }
    /// What most people use every day.
    static let everyday: [Pane] = [.home, .notes, .desk, .history]
    /// Everything else, one click away. Settings sits on its own at the bottom of the sidebar.
    static let more: [Pane] = [.meetings, .collectiviq, .style, .dictionary, .snippets, .rewrite]
    var icon: String {
        switch self {
        case .home: "house"
        case .desk: "square.and.pencil"
        case .notes: "note.text"
        case .meetings: "video"
        case .collectiviq: "bubble.left.and.text.bubble.right"
        case .style: "theatermasks"
        case .dictionary: "character.book.closed"
        case .snippets: "text.badge.plus"
        case .rewrite: "wand.and.stars"
        case .history: "clock.arrow.circlepath"
        case .settings: "gearshape"
        }
    }
}

struct MainView: View {
    @ObservedObject var c: Controller
    @ObservedObject var store: Store
    @StateObject private var ui = UIState()
    @StateObject private var desk = WritingDeskModel()

    var body: some View {
        NavigationSplitView {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    BrandMark(size: 34)
                    Text("Just Say It").font(.title3.weight(.semibold))
                }.padding(.horizontal, 8).padding(.top, 14).padding(.bottom, 14)
                ForEach(Pane.everyday) { p in SidebarRow(pane: p, selection: $ui.pane) }
                Text("MORE").font(.caption2.weight(.semibold)).tracking(0.8).foregroundStyle(store.prefs.appearance.isSR ? BrandStyle.cyan : BrandStyle.muted)
                    .padding(.horizontal, 12).padding(.top, 16).padding(.bottom, 2)
                ForEach(Pane.more) { p in SidebarRow(pane: p, selection: $ui.pane) }
                Spacer(minLength: 12)
                SidebarRow(pane: .settings, selection: $ui.pane)
                Text("Version \(Updater.shared.current)").font(.caption2).foregroundStyle(BrandStyle.muted)
                    .padding(.horizontal, 12).padding(.top, 4).padding(.bottom, 12)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(BrandStyle.surface)
            .navigationSplitViewColumnWidth(min: 200, ideal: 216, max: 250)
        } detail: {
            ScrollView {
                Group {
                    switch ui.pane {
                    case .home: HomePane(c: c, store: store, ui: ui)
                    case .desk: WritingDesk(store: store, model: desk)
                    case .notes: NotesPane(store: store)
                    case .meetings: MeetingsPane(store: store)
                    case .collectiviq: CollectivIQPane(store: store)
                    case .style: StylePane(store: store)
                    case .dictionary: DictionaryPane(store: store)
                    case .snippets: SnippetsPane(store: store)
                    case .rewrite: RewritePane(c: c)
                    case .history: HistoryPane(store: store)
                    case .settings: SettingsPane(c: c, store: store)
                    }
                }
                .padding(30)
                .frame(maxWidth: 1040, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .id(ui.pane) // Open a different workspace section at its top, not the previous scroll offset.
            .background { BrandCanvas() }
            .navigationTitle(ui.pane.rawValue)
            .toolbar {
                Menu {
                    ForEach(Pane.allCases) { pane in Button(pane.rawValue) { ui.pane = pane } }
                } label: { Label("Jump to", systemImage: "square.grid.2x2") }
            }
        }
        .modifier(AppTheme())
        .onAppear { c.refreshPermissions() }
        .onReceive(NotificationCenter.default.publisher(for: .openPane)) { note in
            if let raw = note.object as? String, let p = Pane(rawValue: raw) { ui.pane = p }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in c.refreshPermissions() }
    }
}

/// One page in the sidebar: an icon and a name, with a soft green highlight on the page that's open.
struct SidebarRow: View {
    let pane: Pane
    @Binding var selection: Pane
    var body: some View {
        let on = selection == pane
        Button { selection = pane } label: {
            HStack(spacing: 10) {
                Image(systemName: pane.icon).frame(width: 20).foregroundStyle(on ? BrandStyle.green : BrandStyle.muted)
                Text(pane.rawValue).fontWeight(on ? .semibold : .regular).foregroundStyle(on ? BrandStyle.green : BrandStyle.ink)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(on ? BrandStyle.greenWash : .clear, in: RoundedRectangle(cornerRadius: 9))
            .contentShape(RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: Home

struct HomePane: View {
    @ObservedObject var c: Controller
    @ObservedObject var store: Store
    @ObservedObject var ui: UIState
    @ObservedObject var notes = NoteTaker.shared

    var wpm: Int {
        guard store.prefs.totalSeconds > 5 else { return 0 }
        return Int(Double(store.prefs.totalWords) / (store.prefs.totalSeconds / 60))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // A friendly greeting, the app's state, and nothing else competing for attention.
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Speak freely. Write clearly.").font(.system(size: 30, weight: .semibold))
                    Text("Your words, typed for you. Speech is recognized on this Mac.").foregroundStyle(BrandStyle.muted)
                }
                Spacer(minLength: 16)
                Label(notes.isRecording ? "Taking notes" : c.isDictating ? "Listening" : c.modelReady ? "Ready" : c.modelPreparing ? "Preparing speech" : "Setup needed",
                      systemImage: notes.isRecording ? "record.circle" : c.modelReady ? "checkmark.circle.fill" : c.modelPreparing ? "arrow.triangle.2.circlepath" : "exclamationmark.circle")
                    .font(.callout.weight(.medium)).foregroundStyle(c.modelReady ? BrandStyle.green : BrandStyle.ink)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(c.modelReady ? BrandStyle.greenWash : BrandStyle.surface, in: Capsule())
            }

            // The three things a new person needs, each as its own step.
            HStack(alignment: .top, spacing: 14) {
                step(1, "cursorarrow.click", "Click where you want to type", "Any app: email, chat, a document.")
                step(2, "mic.fill", "Hold \(store.prefs.hotkey.label) and speak", "Keep it held while you talk.")
                step(3, "text.cursor", "Let go", "Your words are typed for you.")
            }

            // Two ways to use it, one main button each.
            HStack(alignment: .top, spacing: 14) {
                action("sparkles", "Polished message", "Hold ⇧ Shift + \(store.prefs.hotkey.label) and say what you want to send. It comes out clear and professional.", nil) {}
                action("note.text", "Meeting notes", notes.isRecording ? "Recording now. Press the button to finish and save." : "Records a meeting and writes the notes. Or press Right Shift three times.",
                       notes.isRecording ? "End Note Taker" : "Start Note Taker") { c.toggleNotes() }
            }

            LanguageOverview(store: store, c: c)

            // Once everything needed is granted this folds away, so the screen stays short.
            DisclosureGroup(c.micGranted && c.axGranted && c.modelReady ? "Device readiness: all set" : "Device readiness: finish setup", isExpanded: $ui.showReadiness) {
                VStack(alignment: .leading, spacing: 10) {
                    PermRow(ok: c.micGranted, title: "Microphone", detail: "To hear you") { c.requestMic() }
                    PermRow(ok: c.axGranted, title: "Accessibility", detail: "To type into other apps and use the hotkey") {
                        Inserter.requestAccessibility()
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                    }
                    PermRow(ok: c.screenGranted, title: "Screen context (optional)", detail: "Reads the visible email or chat. Stays on this Mac.") {
                        ContextReader.requestScreenAccess()
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!)
                    }
                    HStack {
                        PermRow(ok: c.modelReady, title: "Speech models", detail: c.modelStatus) { Task { await c.prepareModel() } }
                            .disabled(c.modelPreparing)
                        if c.modelPreparing { ProgressView().controlSize(.small).accessibilityLabel("Preparing speech models") }
                    }
                    PermRow(ok: TextBrain.aiAvailable, title: "Apple Intelligence", detail: TextBrain.aiAvailable ? "On-device writing available" : "Enable Apple Intelligence for enhanced writing") {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Siri-Settings.extension")!)
                    }
                }.padding(8)
            }

            if let story = Story.bundled { StoryCard(story: story) }

            DisclosureGroup("Keyboard shortcuts & tips") {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Double-tap the dictation key for hands-free. Tap again to finish.", systemImage: "hand.raised")
                    Label("Esc cancels dictation or dismisses its result card.", systemImage: "escape")
                    Label("Right Shift three times starts or ends the Note Taker.", systemImage: "note.text")
                    Label("Control + Option + R rewrites selected text.", systemImage: "wand.and.stars")
                    Label("Say ‘scratch that’, ‘new line’ or ‘new paragraph’.", systemImage: "text.alignleft")
                }
                    .font(.callout).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
            }

            HStack(spacing: 12) {
                Stat(value: "\(store.prefs.totalWords)", label: "words dictated")
                Stat(value: wpm > 0 ? "\(wpm)" : "–", label: "words per minute")
                Stat(value: "\(Int(Double(store.prefs.totalWords) / 40.0)) min", label: "saved vs. typing")
            }

            if !c.lastResult.isEmpty {
                GroupBox("Last dictation") {
                    VStack(alignment: .leading, spacing: 6) {
                        if !c.lastContext.isEmpty {
                            Label(c.lastContext, systemImage: "scope").font(.caption).foregroundStyle(.secondary)
                        }
                        Text(c.lastResult).textSelection(.enabled)
                        Button("Copy") {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(c.lastResult, forType: .string)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(6)
                }
            }
        }
        // Everything needed is granted: fold the setup rows so the three steps stay near the top.
        .onAppear { if c.micGranted && c.axGranted && c.modelReady { ui.showReadiness = false } }
    }

    private func step(_ number: Int, _ icon: String, _ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon).font(.title3).foregroundStyle(BrandStyle.green)
                    .frame(width: 40, height: 40).background(BrandStyle.greenWash, in: RoundedRectangle(cornerRadius: 11))
                Spacer()
                Text("\(number)").font(.title2.weight(.semibold)).foregroundStyle(store.prefs.appearance.isSR ? BrandStyle.cyan : BrandStyle.border)
            }
            Text(title).font(.headline).fixedSize(horizontal: false, vertical: true)
            Text(detail).font(.callout).foregroundStyle(BrandStyle.muted).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading).padding(18).modifier(BrandPanel())
        .accessibilityElement(children: .combine).accessibilityLabel("Step \(number): \(title). \(detail)")
    }

    private func action(_ icon: String, _ title: String, _ detail: String, _ button: String?, _ run: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label { Text(title) } icon: { Image(systemName: icon).foregroundStyle(store.prefs.appearance.isSR ? BrandStyle.cyan : BrandStyle.ink) }.font(.headline)
            Text(detail).font(.callout).foregroundStyle(BrandStyle.muted).fixedSize(horizontal: false, vertical: true)
            if let button {
                Button(button, action: run).buttonStyle(MainButtonStyle(color: notes.isRecording ? .red : BrandStyle.greenFill))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading).padding(18).modifier(BrandPanel())
    }

}

struct LanguageOverview: View {
    @ObservedObject var store: Store
    @ObservedObject var c: Controller
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // One line when all is well: which languages you can speak, and where to change them.
            HStack(spacing: 10) {
                Label { Text("You can speak") } icon: { Image(systemName: "globe").foregroundStyle(store.prefs.appearance.isSR ? BrandStyle.cyan : BrandStyle.ink) }.font(.headline)
                languageLabels
                Spacer(minLength: 8)
                Button("Change") { NotificationCenter.default.post(name: .openPane, object: Pane.settings.rawValue) }.buttonStyle(.borderless)
            }
            if !c.modelReady {
                Text(c.modelStatus).font(.caption).foregroundStyle(.secondary)
                if !c.modelPreparing {
                    Button("Retry speech setup") { Task { await c.prepareModel() } }.buttonStyle(.bordered)
                }
            }
        }.padding(.horizontal, 18).padding(.vertical, 14).frame(maxWidth: .infinity, alignment: .leading)
            .modifier(BrandPanel())
    }
    @ViewBuilder private var languageLabels: some View {
        ForEach(store.prefs.spokenLanguages, id: \.self) { id in
            Text(Controller.languageName(id)).font(.callout.weight(.medium)).foregroundStyle(BrandStyle.green)
                .padding(.horizontal, 12).padding(.vertical, 6).background(BrandStyle.greenWash, in: Capsule())
        }
    }
}

struct PermRow: View {
    let ok: Bool
    let title: String
    let detail: String
    let fix: () -> Void
    var body: some View {
        HStack {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundStyle(ok ? .green : .orange)
            VStack(alignment: .leading) {
                Text(title).bold()
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if !ok { Button("Fix", action: fix) }
        }
    }
}

struct Stat: View {
    let value: String
    let label: String
    var body: some View {
        VStack(alignment: .leading) {
            Text(value).font(.title.bold()).monospacedDigit()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(BrandPanel(radius: 14))
    }
}

// MARK: Tone & Style

struct StylePane: View {
    @ObservedObject var store: Store
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Just Say It detects the app you're typing in and adjusts the tone automatically.")
                .foregroundStyle(.secondary)
            ForEach(AppCategory.allCases) { cat in
                GroupBox(cat.label) {
                    VStack(alignment: .leading, spacing: 8) {
                        Picker("Tone", selection: Binding(
                            get: { store.tone(for: cat) },
                            set: { store.prefs.tones[cat] = $0 })) {
                            ForEach(Tone.allCases) { Text($0.label).tag($0) }
                        }
                        TextField("Personal style, e.g. \"Sign emails with – Stefano\" or \"Never use emojis\"",
                                  text: Binding(get: { store.prefs.customInstructions[cat] ?? "" },
                                                set: { store.prefs.customInstructions[cat] = $0 }))
                    }
                    .padding(6)
                }
            }
        }
    }
}

// MARK: Dictionary

struct DictionaryPane: View {
    @ObservedObject var store: Store
    @StateObject private var f = UIState()

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            GroupBox("My words") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Names, brands, acronyms and jargon. They're fed to the speech engine and always spelled exactly like this.")
                        .font(.caption).foregroundStyle(.secondary)
                    HStack {
                        TextField("e.g. Kubernetes, metoprolol, OpenCode", text: $f.word).onSubmit(addWord)
                        Button("Add", action: addWord)
                    }
                    FlowList(items: store.prefs.vocabulary) { w in store.prefs.vocabulary.removeAll { $0 == w } }
                }
                .padding(6)
            }
            GroupBox("Auto-replace") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Fix words that are always misheard.").font(.caption).foregroundStyle(.secondary)
                    HStack {
                        TextField("When I say…", text: $f.heard)
                        Image(systemName: "arrow.right")
                        TextField("Write…", text: $f.write).onSubmit(addRep)
                        Button("Add", action: addRep)
                    }
                    ForEach(store.prefs.replacements) { r in
                        HStack {
                            Text(r.heard)
                            Image(systemName: "arrow.right").foregroundStyle(.secondary)
                            Text(r.write).bold()
                            Spacer()
                            Button(role: .destructive) { store.prefs.replacements.removeAll { $0.id == r.id } } label: { Image(systemName: "trash") }
                                .buttonStyle(.borderless)
                        }
                    }
                }
                .padding(6)
            }
        }
    }

    func addWord() {
        let w = f.word.trimmingCharacters(in: .whitespaces)
        guard !w.isEmpty, !store.prefs.vocabulary.contains(w) else { return }
        store.prefs.vocabulary.append(w)
        f.word = ""
    }

    func addRep() {
        let h = f.heard.trimmingCharacters(in: .whitespaces), w = f.write.trimmingCharacters(in: .whitespaces)
        guard !h.isEmpty, !w.isEmpty else { return }
        store.prefs.replacements.append(Replacement(heard: h, write: w))
        f.heard = ""; f.write = ""
    }
}

struct FlowList: View {
    let items: [String]
    let remove: (String) -> Void
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), alignment: .leading)], alignment: .leading, spacing: 6) {
            ForEach(items, id: \.self) { w in
                HStack(spacing: 4) {
                    Text(w).lineLimit(1)
                    Button { remove(w) } label: { Image(systemName: "xmark.circle.fill") }.buttonStyle(.borderless)
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(Capsule().fill(.quaternary))
            }
        }
    }
}

// MARK: Snippets

struct SnippetsPane: View {
    @ObservedObject var store: Store
    @StateObject private var f = UIState()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Say the trigger on its own (or \"insert <trigger>\" mid-sentence) to paste the full text.")
                .foregroundStyle(.secondary)
            GroupBox("New snippet") {
                VStack(alignment: .leading) {
                    TextField("Trigger phrase, e.g. \"my address\"", text: $f.trigger)
                    TextEditor(text: $f.text).frame(height: 80).font(.body)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(.quaternary))
                    Button("Add snippet") {
                        let t = f.trigger.trimmingCharacters(in: .whitespaces)
                        guard !t.isEmpty, !f.text.isEmpty else { return }
                        store.prefs.snippets.append(Snippet(trigger: t, text: f.text))
                        f.trigger = ""; f.text = ""
                    }
                }
                .padding(6)
            }
            ForEach(store.prefs.snippets) { s in
                GroupBox {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading) {
                            Text("“\(s.trigger)”").bold()
                            Text(s.text).font(.callout).foregroundStyle(.secondary).lineLimit(4)
                        }
                        Spacer()
                        Button(role: .destructive) { store.prefs.snippets.removeAll { $0.id == s.id } } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless)
                    }
                    .padding(4)
                }
            }
        }
    }
}

// MARK: Rewrite

struct RewritePane: View {
    @ObservedObject var c: Controller
    @StateObject private var f = UIState()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Select text in any app and press ⌃⌥R, or use the menu bar › Rewrite. You can also paste text here.")
                .foregroundStyle(.secondary)
            TextEditor(text: $f.input).frame(height: 120).font(.body)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(.quaternary))
            HStack {
                ForEach(RewriteStyle.allCases) { s in
                    Button(s.label) {
                        let src = f.input.isEmpty ? c.lastResult : f.input
                        guard !src.isEmpty else { return }
                        f.busy = true
                        Task {
                            f.output = await TextBrain.rewrite(src, style: s) ?? "Rewrite unavailable. Turn on Apple Intelligence."
                            f.busy = false
                        }
                    }
                }
                if f.busy { ProgressView().controlSize(.small) }
            }
            .disabled(f.busy)
            if !f.output.isEmpty {
                GroupBox {
                    VStack(alignment: .leading) {
                        Text(f.output).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                        Button("Copy") {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(f.output, forType: .string)
                        }
                    }
                    .padding(6)
                }
            }
        }
    }
}

// MARK: History

struct HistoryPane: View {
    @ObservedObject var store: Store
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(store.history.count) recent dictations (stored only on this Mac)").foregroundStyle(.secondary)
                Spacer()
                Button("Clear") { store.history.removeAll() }
            }
            ForEach(store.history) { h in
                GroupBox {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(h.app).font(.caption.bold())
                            Text(h.date, style: .relative).font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Button("Copy") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(h.final, forType: .string)
                            }
                            .buttonStyle(.borderless)
                        }
                        Text(h.final).textSelection(.enabled)
                        if h.raw != h.final {
                            Text("Heard: " + h.raw).font(.caption).foregroundStyle(.tertiary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(4)
                }
            }
        }
    }
}

// MARK: Settings

struct SettingsPane: View {
    @ObservedObject var c: Controller
    @ObservedObject var store: Store
    @StateObject private var f = UIState()

    var body: some View {
        Form {
            AppearanceSettings(store: store)
            Picker("Dictation hotkey", selection: Binding(get: { store.prefs.hotkey }, set: { c.setHotkey($0) })) {
                ForEach(HotkeyChoice.allCases) { Text($0.label).tag($0) }
            }
            Text("Default: hold Right ⌘ Command to dictate. Add ⇧ Shift for enhanced writing, in either press order. Left Command is not captured.")
                .font(.caption).foregroundStyle(.secondary)
            Section {
                Picker("Language 1 (main)", selection: Binding(get: { store.prefs.localeID }, set: { v in
                    store.prefs.localeID = v
                    store.prefs.languages.removeAll { $0 == v }
                    Task { await c.prepareModel() }
                })) {
                    ForEach(f.locales, id: \.identifier) { l in Text(Controller.languageName(l.identifier)).tag(l.identifier) }
                }
                ForEach(0..<3, id: \.self) { i in
                    Picker("Language \(i + 2)", selection: Binding(
                        get: { i < store.prefs.languages.count ? store.prefs.languages[i] : "" },
                        set: { v in
                            var l = store.prefs.languages
                            if i < l.count { l[i] = v } else if !v.isEmpty { l.append(v) }
                            var seen: Set<String> = [store.prefs.localeID]
                            store.prefs.languages = l.filter { !$0.isEmpty && seen.insert($0).inserted }
                            Task { await c.prepareModel() }
                        })) {
                        Text("None").tag("")
                        ForEach(f.locales.filter { $0.identifier != store.prefs.localeID }, id: \.identifier) { l in
                            Text(Controller.languageName(l.identifier)).tag(l.identifier)
                        }
                    }
                    .disabled(i > store.prefs.languages.count)
                }
            } header: {
                Text("Languages you speak")
            } footer: {
                Text("Pick every language you speak (for example English and Spanish). Just Say It listens in all of them at once and works out which one you're using, phrase by phrase – switch in the middle of a sentence without saying so. Each extra language downloads once.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Label("English + Spanish by default", systemImage: "globe")
                Spacer()
                Button("Restore English + Spanish") {
                    store.prefs.restoreEnglishSpanish()
                    Task { await c.prepareModel() }
                }.disabled(c.modelPreparing)
            }
            Picker("Scribe tone (hold the key + ⇧ Shift)", selection: $store.prefs.scribeTone) {
                ForEach([Tone.formal, .professional, .casual]) { Text($0.label).tag($0) }
            }
            Toggle("Smart AI cleanup (fillers, self-corrections, lists, tone)", isOn: $store.prefs.aiCleanup)
            LearningSection(store: store)
            Toggle("Insert automatically into the selected text box", isOn: $store.prefs.autoInsert)
            Toggle("Always show the result card (to edit, copy or rewrite)", isOn: $store.prefs.showResultCard)
            Toggle("Use what's on screen as context (needs Screen Recording)", isOn: $store.prefs.useScreenContext)
            Toggle("Note Taker: Right ⇧ Shift × 3 starts/stops it", isOn: $store.prefs.noteTakerEnabled)
            Toggle("Note Taker: also record computer audio (the other people on a call)", isOn: $store.prefs.noteCaptureSystemAudio)
            CaptionSettings(store: store)
            Toggle("Start Just Say It when I log in to my Mac", isOn: Binding(
                get: { store.prefs.startAtLogin },
                set: { store.prefs.startAtLogin = $0; LoginItem.set($0) }))
            Toggle("Play start/stop sounds", isOn: $store.prefs.playSounds)
            Toggle("Restore my clipboard after inserting", isOn: $store.prefs.restoreClipboard)
            Text(c.modelStatus).font(.caption).foregroundStyle(.secondary)
            UpdatesSection(store: store)
            SupportSettings(c: c, store: store)
        }
        .formStyle(.grouped)
        .task {
            let all = await DictationTranscriber.supportedLocales
            f.locales = all.sorted { ($0.identifier) < ($1.identifier) }
        }
    }
}

/// Settings › Learning: what Just Say It has learned, and a way to reset it.
struct LearningSection: View {
    @ObservedObject var store: Store
    @ObservedObject var learner = Learner.shared

    var body: some View {
        Section {
            Toggle("Learn from my corrections, names and writing style", isOn: $store.prefs.learningEnabled)
            if store.prefs.learningEnabled {
                let d = learner.data
                Text("\(d.dictations) dictations · \(d.edits) corrections · \(learner.fixes.count) automatic fixes · \(learner.terms.count) names and terms")
                    .font(.caption).foregroundStyle(.secondary)
                if !learner.fixes.isEmpty {
                    DisclosureGroup("Automatic fixes") {
                        ForEach(learner.fixes, id: \.heard) { r in
                            HStack {
                                Text("\(r.heard) → \(r.write)")
                                Spacer()
                                Button(role: .destructive) { learner.forget(correction: r.heard) } label: { Image(systemName: "trash") }
                                    .buttonStyle(.borderless)
                            }
                        }
                    }
                }
                Button("Forget everything learned", role: .destructive) { learner.forgetAll() }
            }
        } header: {
            Text("Gets smarter as you use it")
        } footer: {
            Text("When you fix a word in the result card before inserting, Just Say It remembers it: after the same fix twice it's corrected automatically, and names you fix are recognised next time. It learns language usage; generated drafts are not reused as AI writing examples. Everything stays on this Mac.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

extension Notification.Name {
    static let openPane = Notification.Name("JustSayIt.openPane")
}

@MainActor
final class UIState: ObservableObject {
    @Published var pane: Pane = .home
    @Published var word = ""
    @Published var heard = ""
    @Published var write = ""
    @Published var trigger = ""
    @Published var text = ""
    @Published var input = ""
    @Published var output = ""
    @Published var search = ""
    @Published var busy = false
    @Published var locales: [Locale] = []
    /// Home: the setup rows are open until everything needed is granted.
    @Published var showReadiness = true
}

// MARK: Note Taker

struct NotesPane: View {
    @ObservedObject var store: Store
    @ObservedObject var n = NoteTaker.shared
    @StateObject private var ui = UIState()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Press **Right ⇧ Shift three times** to start recording a conversation, and three times again to stop. You get a live transcript, then a summary with key points, decisions and action items.")
                .foregroundStyle(.secondary)
            HStack {
                Button { n.toggle() } label: {
                    Label(n.isRecording ? "End Note Taker" : "Start Note Taker", systemImage: n.isRecording ? "stop.fill" : "record.circle")
                }
                .buttonStyle(MainButtonStyle(color: n.isRecording ? .red : BrandStyle.greenFill))
                Button("Show live window") { NoteWindow.shared.show() }
                Button("Open notes folder") { NSWorkspace.shared.open(NoteTaker.notesDir) }
            }
            GroupBox("What gets recorded") {
                VStack(alignment: .leading, spacing: 6) {
                    Label("**Me:** your microphone", systemImage: "mic")
                    Label(store.prefs.noteCaptureSystemAudio
                          ? (ContextReader.hasScreenAccess ? "**Others:** computer audio (Zoom, Meet, Teams…)" : "**Others:** needs Screen Recording permission (Home › Fix)")
                          : "**Others:** off (turn on in Settings)", systemImage: "speaker.wave.2")
                    Text("Transcribed on this Mac. Plain-text notes are saved in Documents › Just Say It Notes. Always tell people when you're recording them.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }
            Label("Send recordings to CollectivIQ: see **CollectivIQ** in the sidebar.", systemImage: "bubble.left.and.text.bubble.right")
                .font(.caption).foregroundStyle(.secondary)
            Text("Saved notes").font(.headline)
            TextField("Search saved note titles", text: $ui.search).textFieldStyle(.roundedBorder)
            HStack {
                Picker("Sort notes", selection: $store.prefs.noteSort) { ForEach(NoteSort.allCases) { Text($0.label).tag($0) } }.frame(maxWidth: 230)
                Spacer()
                Text("\(matchingNotes.count) notes").font(.caption).foregroundStyle(.secondary)
            }
            if n.saved.isEmpty {
                Text("No notes yet.").foregroundStyle(.secondary)
            }
            if !ui.search.isEmpty && matchingNotes.isEmpty { Text("No matching titles. Try a shorter search.").foregroundStyle(.secondary) }
            ForEach(matchingNotes) { note in
                HStack {
                    Image(systemName: "doc.text")
                    Text(note.title)
                    Spacer()
                    Text(note.date, style: .relative).font(.caption).foregroundStyle(.secondary)
                    Button("Open") { NSWorkspace.shared.open(note.url) }
                    Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([note.url]) }
                    Button("Copy") {
                        do {
                            guard (try note.url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0) <= 5_000_000 else { throw CocoaError(.fileReadTooLarge) }
                            let text = try String(contentsOf: note.url, encoding: .utf8)
                            NSPasteboard.general.clearContents(); NSPasteboard.general.setString(text, forType: .string)
                            ui.output = "Copied note as text."
                        } catch { ui.output = "Could not copy note: \(error.localizedDescription)" }
                    }
                }
                .padding(12).modifier(BrandPanel(radius: 12))
            }
            if !ui.output.isEmpty { Text(ui.output).font(.caption).foregroundStyle(.secondary) }
        }
        .onAppear { n.refreshSaved() }
    }
    private var matchingNotes: [SavedNote] {
        n.saved.filter { ui.search.isEmpty || $0.title.localizedCaseInsensitiveContains(ui.search) }.sorted { a, b in
            switch store.prefs.noteSort {
            case .newest: a.date > b.date
            case .oldest: a.date < b.date
            case .title: a.title.localizedStandardCompare(b.title) == .orderedAscending
            }
        }
    }
}

// MARK: Meetings (calendar auto-join)

struct MeetingsPane: View {
    @ObservedObject var store: Store
    @ObservedObject var aj = AutoJoin.shared
    @ObservedObject var calls = CallWatcher.shared
    @ObservedObject var notes = NoteTaker.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Just Say It reads your Google and Microsoft calendars, joins your **Zoom, Google Meet and Microsoft Teams** calls on time, and takes notes automatically.")
                .foregroundStyle(.secondary)

            GroupBox("1. Connect your calendars") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: aj.hasAccess ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                            .foregroundStyle(aj.hasAccess ? .green : .orange)
                        Text(aj.hasAccess ? "Calendar access granted" : "Allow Just Say It to read your calendars")
                        Spacer()
                        if !aj.hasAccess { Button("Allow access") { aj.requestAccess() } }
                    }
                    Text("Add your **Google** and **Microsoft (Outlook/Exchange/Office 365)** accounts in **System Settings › Internet Accounts** and turn on Calendars. They then appear below.")
                        .font(.caption).foregroundStyle(.secondary)
                    Button("Open Internet Accounts") {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Internet-Accounts-Settings.extension")!)
                    }
                    if aj.hasAccess {
                        Divider()
                        Text("Calendars to watch").font(.caption.bold())
                        ForEach(aj.calendars, id: \.calendarIdentifier) { c in
                            Toggle(isOn: Binding(get: { aj.isCalendarIncluded(c) }, set: { aj.setCalendar(c, included: $0) })) {
                                HStack(spacing: 6) {
                                    Circle().fill(Color(cgColor: c.cgColor)).frame(width: 8, height: 8)
                                    Text(c.title)
                                    Text(c.source.title).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            GroupBox("Record every live call automatically") {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("When a call starts in any of these apps, record and transcribe it", isOn: $store.prefs.autoRecordCalls)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), alignment: .leading)], alignment: .leading, spacing: 4) {
                        ForEach(CallApps.services) { svc in
                            Toggle(svc.name, isOn: Binding(
                                get: { store.prefs.isCallServiceEnabled(svc.id) },
                                set: { on in
                                    switch svc.id {
                                    case "teams": store.prefs.recordTeamsCalls = on
                                    case "zoom": store.prefs.recordZoomCalls = on
                                    case "meet": store.prefs.recordMeetCalls = on
                                    default: break
                                    }
                                    store.prefs.disabledCallServices.removeAll { $0 == svc.id }
                                    if !on && !["teams", "zoom", "meet"].contains(svc.id) { store.prefs.disabledCallServices.append(svc.id) }
                                }))
                        }
                    }
                    .disabled(!store.prefs.autoRecordCalls)
                    Text("Desktop apps and web calls in Chrome, Edge, Safari, Brave, Arc or Firefox. Recording starts a few seconds after a call uses your microphone and **keeps going until that call ends** – muting, other meetings starting or calendar end times never stop it. Press **End Note Taker** to finish it yourself. To record the other people too, allow **Screen Recording** on the Home page.")
                        .font(.caption).foregroundStyle(.secondary)
                    if notes.isRecording {
                        HStack {
                            Label(calls.activeCall.map { "Recording: \($0.title) (\($0.service.name))" } ?? "Note Taker is recording",
                                  systemImage: "record.circle").foregroundStyle(.red)
                            Spacer()
                            Button("End Note Taker") { notes.endByUser() }.buttonStyle(.borderedProminent).tint(.red)
                        }
                    } else if !calls.status.isEmpty {
                        Text(calls.status).font(.caption).foregroundStyle(.purple)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            GroupBox("2. Automatic joining") {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("Join my calendar calls automatically", isOn: $store.prefs.autoJoinEnabled)
                    Toggle("Start the Note Taker for each call (keeps going until the call ends or you press End Note Taker)", isOn: $store.prefs.autoJoinStartNotes)
                    Picker("Join", selection: $store.prefs.autoJoinLeadSeconds) {
                        Text("At start time").tag(0)
                        Text("1 minute early").tag(60)
                        Text("2 minutes early").tag(120)
                        Text("5 minutes early").tag(300)
                    }
                    .frame(maxWidth: 320)
                    Text("Zoom opens directly in the Zoom app. Google Meet and Teams open their join screen in your browser or Teams app; the first time, sign in and choose “remember” so later calls connect straight away. Only calls you haven't declined are joined.")
                        .font(.caption).foregroundStyle(.secondary)
                    if !aj.lastAction.isEmpty { Text(aj.lastAction).font(.caption).foregroundStyle(.purple) }
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            HStack {
                Text("Upcoming calls").font(.headline)
                Spacer()
                Button("Refresh") { aj.refresh() }
            }
            if aj.upcoming.isEmpty {
                Text(aj.hasAccess ? "No Zoom, Meet or Teams calls in the next 36 hours." : "Connect your calendars to see your calls.")
                    .foregroundStyle(.secondary)
            }
            ForEach(aj.upcoming) { m in
                HStack(alignment: .top) {
                    Image(systemName: m.link.platform == .zoom ? "video.fill" : (m.link.platform == .meet ? "person.2.wave.2.fill" : "person.3.fill"))
                        .foregroundStyle(.purple).frame(width: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(m.title).bold()
                        Text("\(m.start.formatted(date: .abbreviated, time: .shortened)) – \(m.end.formatted(date: .omitted, time: .shortened)) · \(m.link.platform.rawValue)")
                            .font(.caption).foregroundStyle(.secondary)
                        Text(m.calendar).font(.caption2).foregroundStyle(.tertiary)
                    }
                    Spacer()
                    if aj.current?.id == m.id {
                        Text("In call").font(.caption.bold()).foregroundStyle(.red)
                    }
                    Button("Join now") { aj.join(m, automatic: false) }
                }
            }
        }
        .onAppear { aj.refresh() }
    }
}

// MARK: Updates

struct UpdatesSection: View {
    @ObservedObject var store: Store
    @ObservedObject var u = Updater.shared

    var body: some View {
        Section("Updates") {
            Toggle("Check for updates automatically", isOn: $store.prefs.checkForUpdates)
            Toggle("Install published releases automatically when idle", isOn: $store.prefs.installUpdatesAutomatically)
                .disabled(!store.prefs.checkForUpdates)
            Text("Checks daily while running—more than twice a week. Installation waits for recordings, dictation, result cards and CollectivIQ sends to finish.")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Text("Version \(u.current)")
                Spacer()
                if u.installing { ProgressView().controlSize(.small) }
                if u.updateAvailable, let v = u.latest {
                    Button("Install \(v)") { u.install() }.buttonStyle(MainButtonStyle()).disabled(u.installing)
                } else {
                    Button("Check now") { Task { await u.check(userInitiated: true) } }.disabled(u.installing)
                }
            }
            if !u.status.isEmpty { Text(u.status).font(.caption).foregroundStyle(.secondary) }
        }
    }
}

struct CaptionSettings: View {
    @ObservedObject var store: Store
    @ObservedObject var connector = CaptionConnector.shared
    @ObservedObject var notes = NoteTaker.shared
    var body: some View {
        Section {
            Toggle("Add meeting captions with speaker names", isOn: $store.prefs.captureMeetingCaptions)
            Label(notes.isRecording ? connector.status : store.prefs.captureMeetingCaptions ? "Enabled · start a recording, then start browser capture" : "Off · local transcription is unchanged", systemImage: "captions.bubble")
                .font(.callout).foregroundStyle(.secondary)
            HStack {
                Button("Set up browser connector") { connector.openSetup() }
                Button("Import transcript…") { connector.importTranscript() }.disabled(!notes.isRecording)
            }
        } header: { Text("Meeting intelligence") } footer: {
            Text("Optional Teams web / Google Meet connector. Turn on captions in the meeting and start capture from the extension. Speaker labels are supplied by the platform. Local audio remains a separate backup. Teams desktop: import an authorised VTT, SRT or TXT export. No meeting permissions are bypassed.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

// MARK: CollectivIQ

/// Delivery health: what's waiting, why, how to fix it, and the catch-up for older notes.
struct DeliveryStatus: View {
    @ObservedObject var store: Store
    @ObservedObject var delivery = CIQDelivery.shared
    @ObservedObject var sender = CIQSender.shared
    @ObservedObject var notes = NoteTaker.shared

    var body: some View {
        let owed = delivery.owedCount, older = delivery.untriedCount
        VStack(alignment: .leading, spacing: 8) {
            if let problem = delivery.currentProblem, owed > 0 || !store.prefs.ciqEnabled {
                VStack(alignment: .leading, spacing: 4) {
                    let count = problem == .off ? owed + older : owed
                    Label("\(count) note\(count == 1 ? "" : "s") not sent · \(problem.why)", systemImage: "exclamationmark.triangle.fill")
                        .font(.callout.weight(.semibold)).foregroundStyle(.orange)
                    Text("How to fix: " + problem.fix).font(.caption)
                    if problem == .signedOut { Button("Sign in to CollectivIQ") { CollectivIQ.showWindow(signIn: true) } }
                }
                .padding(10).background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            } else if store.prefs.ciqEnabled {
                Label(sender.isBusy ? "Sending to your Notetaker DDR…" : "Every note is saved in your Notetaker DDR.", systemImage: sender.isBusy ? "arrow.up.circle" : "checkmark.seal.fill")
                    .font(.caption).foregroundStyle(.green)
            }
            HStack {
                if owed > 0 {
                    Button("Send \(owed) waiting note\(owed == 1 ? "" : "s") now") { delivery.sendOwedNow() }
                        .disabled(!store.prefs.ciqEnabled || sender.isBusy)
                }
                if older > 0 {
                    Button("Send \(older) older note\(older == 1 ? "" : "s") now") { delivery.sendUntried() }
                        .disabled(!store.prefs.ciqEnabled || sender.isBusy)
                }
            }
            if delivery.unverifiedCount > 0 {
                let n = delivery.unverifiedCount
                Text("\(n) note\(n == 1 ? " was" : "s were") sent, but CollectivIQ didn't show \(n == 1 ? "it" : "them") in your Notetaker DDR, so \(n == 1 ? "it stays" : "they stay") on this Mac. Check the DDR; resending may create a duplicate.")
                    .font(.caption2).foregroundStyle(.orange)
                Button("Resend \(n) unconfirmed note\(n == 1 ? "" : "s")") { delivery.resendUnverified() }
                    .disabled(!store.prefs.ciqEnabled || sender.isBusy)
            }
            Text("Once CollectivIQ shows a note in your Notetaker DDR, its files on this Mac move to the Trash.")
                .font(.caption2).foregroundStyle(.secondary)
            if older > 0 {
                Text("\(older) older note\(older == 1 ? " is" : "s are") going to your Notetaker DDR, 10 at a time while Just Say It is idle. Notes sent before this update may arrive a second time.")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .onAppear { notes.refreshSaved() }
    }
}

struct CollectivIQPane: View {
    @ObservedObject var store: Store
    @ObservedObject var sender = CIQSender.shared
    @ObservedObject var n = NoteTaker.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Connect Just Say It to **CollectivIQ**. After every Note Taker recording, the transcript is sent to your **Notetaker DDR** from **inside Just Say It**, with no browser needed.")
                .foregroundStyle(.secondary)

            GroupBox("1. Sign in to CollectivIQ") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Opens CollectivIQ in a Just Say It window. Sign in once with your own email and password and tick **Remember me**. The window keeps you signed in.")
                        .font(.callout)
                    Button {
                        CollectivIQ.showWindow(signIn: true)
                    } label: { Label("Sign in to CollectivIQ", systemImage: "person.crop.circle.badge.checkmark") }
                    .buttonStyle(MainButtonStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            GroupBox("2. Turn it on") {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("Send every note to CollectivIQ automatically", isOn: $store.prefs.ciqEnabled)
                        .onChange(of: store.prefs.ciqEnabled) { if store.prefs.ciqEnabled { CIQDelivery.shared.retryDue() } }
                    Text(store.prefs.ciqEnabled ? "✓ On: every saved note, including older ones, goes to your Notetaker DDR. If one can't be sent, you'll see why, and it's retried by itself." : "Off: notes are only saved on this Mac. Once you turn this on, every note, including older ones, goes to your Notetaker DDR.")
                        .font(.caption).foregroundStyle(store.prefs.ciqEnabled ? .green : .secondary)
                    DeliveryStatus(store: store)
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            GroupBox("Where your notes go") {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Every note goes to your **\(CiqRoute.notetakerName(store.prefs.ciqDDRName))** DDR, as the **raw transcript**, exactly as heard. Nowhere else.", systemImage: "person.crop.square")
                    HStack {
                        Text("Notetaker DDR name")
                        TextField("Notetaker", text: $store.prefs.ciqDDRName).frame(maxWidth: 220)
                    }
                    Text("If that DDR isn't found, the note waits on this Mac and you'll see how to fix it. It is never sent to another DDR or chat.")
                        .font(.caption).foregroundStyle(.secondary)
                    if !sender.lastRoute.isEmpty {
                        Text("Last recording: \(sender.lastRoute)").font(.caption).foregroundStyle(.green)
                    }
                    Toggle("Show a live preview while sending to CollectivIQ", isOn: $store.prefs.ciqShowPreview)
                    Text(store.prefs.ciqShowPreview ? "The CollectivIQ window stays open so you can watch the notes being sent." : "Sending happens invisibly in the background; the window opens only if you need to sign in.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            GroupBox("3. Your prompt") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your Notetaker DDR gets the raw transcript and uses its own instructions, so this prompt is not sent. Keep it here to paste into the DDR's instructions if you want the same 16 sections.").font(.caption).foregroundStyle(.secondary)
                    TextEditor(text: $store.prefs.ciqPrompt)
                        .font(.callout).frame(height: 260)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(.quaternary))
                    Button("Reset to the standard meeting prompt") { store.prefs.ciqPrompt = CollectivIQ.defaultPrompt }
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            GroupBox("How it works") {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Press **Right ⇧ three times** to start the Note Taker, and three times again to stop.", systemImage: "1.circle")
                    Label("The note is saved in Documents › Just Say It Notes.", systemImage: "2.circle")
                    Label("It's sent right away to your Notetaker DDR – no questions.", systemImage: "3.circle")
                    Label("If you aren't signed in yet, sign in in that window, and the transcript is sent right after.", systemImage: "4.circle")
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }

            HStack {
                Button("Open CollectivIQ") { CollectivIQ.showWindow() }
                if let u = n.lastNoteURL ?? n.saved.first?.url, let text = try? String(contentsOf: u, encoding: .utf8) {
                    Button("Send my last note now") {
                        CollectivIQ.send(title: u.deletingPathExtension().lastPathComponent, transcript: text, note: u.lastPathComponent, force: true)
                    }
                }
            }
        }
        .onAppear { n.refreshSaved() }
    }
}
