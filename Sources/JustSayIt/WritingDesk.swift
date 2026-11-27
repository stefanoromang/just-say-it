// Just Say It – Stefano Roman Gunness · MIT License
import AppKit
import SwiftUI

@MainActor
final class WritingDeskModel: ObservableObject {
    @Published var text = ""
    @Published var find = ""
    @Published var replacement = ""
    @Published var caseSensitive = false
    @Published var previous: String?
    @Published var status = "A private scratchpad. Nothing is sent or saved automatically."

    func change(_ next: String) {
        guard next != text else { return }
        previous = text; text = next
        status = "Changed locally · Undo is available."
    }
    func undo() {
        guard let previous else { return }
        text = previous; self.previous = nil; status = "Last tool action undone."
    }
    func importText() {
        let panel = NSOpenPanel(); panel.title = "Import UTF-8 text"; panel.allowsMultipleSelection = false; panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            guard (try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0) <= 2_000_000 else { throw CocoaError(.fileReadTooLarge) }
            change(try String(contentsOf: url, encoding: .utf8))
            status = "Imported text into the scratchpad; the original file is unchanged."
        } catch { status = "Import failed: \(error.localizedDescription)" }
    }
    func exportText() {
        let panel = NSSavePanel(); panel.title = "Export writing desk"; panel.nameFieldStringValue = "Just Say It draft.txt"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { try text.write(to: url, atomically: true, encoding: .utf8); status = "Text exported." }
        catch { status = "Export failed: \(error.localizedDescription)" }
    }
}

@MainActor
struct WritingDesk: View {
    @ObservedObject var store: Store
    @StateObject private var model: WritingDeskModel
    init(store: Store, model: WritingDeskModel? = nil) {
        self.store = store
        _model = StateObject(wrappedValue: model ?? WritingDeskModel())
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Label("THE WRITING DESK", systemImage: "square.and.pencil")
                        .font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(BrandStyle.cyan)
                    Text("A little space for your next big thought.").font(.title2.weight(.semibold))
                    Text("Tidy, format and export text. Local tools, no AI required.").foregroundStyle(BrandStyle.muted)
                }
                Spacer()
            }
            Rectangle().fill(BrandStyle.spectrum).frame(height: 2).accessibilityHidden(true)
            HStack {
                Button("Import text…") { model.importText() }
                Button("Export .txt…") { model.exportText() }.disabled(model.text.isEmpty)
                Button("Copy plain text") { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(model.text, forType: .string); model.status = "Copied as plain text." }.disabled(model.text.isEmpty)
                Spacer()
                Button("Undo tool action") { model.undo() }.disabled(model.previous == nil)
            }
            TextEditor(text: $model.text).font(.system(size: CGFloat(store.prefs.readingSize)))
                .frame(minHeight: 260).padding(14).scrollContentBackground(.hidden)
                .background(BrandStyle.editor, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(BrandStyle.border))
                .accessibilityLabel("Writing desk text")
            HStack {
                Text("\(model.text.split(whereSeparator: \.isWhitespace).count) words · \(model.text.count) characters").monospacedDigit()
                Spacer()
                Picker("Reading size", selection: $store.prefs.readingSize) { Text("Small").tag(14); Text("Comfortable").tag(17); Text("Large").tag(20) }.frame(maxWidth: 230)
            }.font(.caption).foregroundStyle(BrandStyle.muted)
            GroupBox("Find & replace · explicit changes only") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        TextField("Find literal text", text: $model.find)
                        TextField("Replace with", text: $model.replacement)
                    }.textFieldStyle(.roundedBorder)
                    HStack {
                        Toggle("Match case", isOn: $model.caseSensitive)
                        Text("Matches: \(WritingTools.occurrences(model.find, in: model.text, caseSensitive: model.caseSensitive))").foregroundStyle(BrandStyle.muted)
                        Spacer()
                        Button("Replace all") { model.change(WritingTools.replacing(model.find, with: model.replacement, in: model.text, caseSensitive: model.caseSensitive)) }.disabled(model.find.isEmpty)
                    }
                }.padding(8)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 170))], spacing: 10) {
                ForEach(WritingAction.allCases) { action in
                    Button(action.label) { model.change(WritingTools.apply(action, to: model.text)) }.frame(maxWidth: .infinity).disabled(model.text.isEmpty)
                }
            }
            Text(model.status).font(.caption).foregroundStyle(BrandStyle.muted).textSelection(.enabled)
            Text("Formatting tools can intentionally change layout or punctuation. Undo the last tool action if needed. Your scratchpad stays while you switch sections; export it before quitting the app.")
                .font(.caption).foregroundStyle(BrandStyle.muted)
        }
    }
}
