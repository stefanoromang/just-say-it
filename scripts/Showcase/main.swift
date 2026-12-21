// Real production SwiftUI views, synthetic text only. Does not boot recording, hotkeys or CIQ.
import AppKit
import SwiftUI

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let output = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

@MainActor func capture<V: View>(_ view: V, name: String, size: NSSize, appearance: NSAppearance.Name) throws {
    let host = NSHostingView(rootView: view)
    let window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.titled], backing: .buffered, defer: false)
    window.title = "Just Say It · sample workspace"
    window.appearance = NSAppearance(named: appearance)
    window.contentView = host
    window.orderFrontRegardless()
    host.frame = NSRect(origin: .zero, size: size)
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.3))
    guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { throw CocoaError(.fileWriteUnknown) }
    host.cacheDisplay(in: host.bounds, to: rep)
    guard let data = rep.representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
    try data.write(to: output.appendingPathComponent(name + ".png"))
    window.orderOut(nil)
}

MainActor.assumeIsolated {
    do {
        let desk = WritingDeskModel()
        desk.text = "Small ideas. Clear next steps.\n\nReview the launch plan on Thursday.\nSend the updated budget on Friday.\nConfirm the English and Spanish voice tests.\n\nRevisar el plan de lanzamiento el jueves.\nEnviar el presupuesto actualizado el viernes."
        desk.find = "Friday"
        desk.status = "Sample text only · production Writing Desk view · no private data"
        let original = desk.text
        desk.change("Temporary tool result"); desk.undo()
        precondition(desk.text == original && desk.previous == nil, "The actual desk undo must restore the original")
        desk.status = "Sample text only · production Writing Desk view · no private data"
        try capture(VStack(alignment: .leading, spacing: 12) {
            HStack { BrandMark(size: 52); VStack(alignment: .leading) { Text("Just Say It").font(.title2.bold()); Text("Your voice. Your words. Your little writing desk.").foregroundStyle(BrandStyle.muted) }; Spacer() }
            Divider()
            WritingDesk(store: Store.shared, model: desk)
        }.padding(24).modifier(AppTheme()), name: "writing-desk", size: NSSize(width: 1100, height: 940), appearance: .darkAqua)
        try capture(WritingDesk(store: Store.shared, model: desk).padding(24)
            .foregroundStyle(BrandStyle.ink).tint(Store.shared.prefs.palette.ink)
            .buttonStyle(.bordered).groupBoxStyle(BrandGroupBoxStyle()).background { BrandCanvas() }
            .preferredColorScheme(.light), name: "writing-desk-light", size: NSSize(width: 1100, height: 840), appearance: .aqua)
        try capture(VStack(alignment: .leading, spacing: 20) {
            HStack { BrandMark(size: 64); Text("Make yourself at home.").font(.largeTitle.weight(.semibold)); Spacer() }
            Form { AppearanceSettings(store: Store.shared) }.formStyle(.grouped).scrollContentBackground(.hidden)
            Text("Production appearance controls · sample showcase · choices remain unchanged").font(.caption).foregroundStyle(BrandStyle.muted)
        }.padding(24).modifier(AppTheme()), name: "appearance", size: NSSize(width: 900, height: 650), appearance: Store.shared.prefs.appearance == .light ? .aqua : .darkAqua)
        let story = Story.parse(try String(contentsOfFile: "assets/story.txt", encoding: .utf8))!
        // A fixed frame: the card's flexible width otherwise lets the window grow to an enormous height.
        try capture(StoryCard(story: story).padding(24).frame(width: 860, height: 500).modifier(AppTheme()), name: "story", size: NSSize(width: 860, height: 500), appearance: .darkAqua)
        let result = ResultModel()
        result.text = "The launch review is on Thursday. I’ll send the updated budget on Friday so we can agree on the next steps.\n\nLa revisión del lanzamiento es el jueves. Enviaré el presupuesto actualizado el viernes."
        result.mode = "Enhanced writing"; result.note = "Sample result · no email or microphone data used"
        try capture(ResultView(m: result, onInsert: {}, onCopy: {}, onRewrite: { _ in }, onRetry: {}, onClose: {}), name: "result-card", size: NSSize(width: 512, height: 480), appearance: .darkAqua)
        // The whole window as a new person first sees it, in the default light look and in dark.
        // Nothing is booted, so setup shows as not yet granted.
        try capture(MainView(c: Controller.shared, store: Store.shared).preferredColorScheme(.light), name: "home", size: NSSize(width: 1180, height: 820), appearance: .aqua)
        try capture(MainView(c: Controller.shared, store: Store.shared).preferredColorScheme(.dark), name: "home-dark", size: NSSize(width: 1180, height: 820), appearance: .darkAqua)
        // SR Mode, Stefano Roman's own colors, in light and dark.
        for (mode, name) in [(AppAppearance.srLight, "home-sr-light"), (.srDark, "home-sr-dark")] {
            Store.shared.prefs.appearance = mode
            try capture(MainView(c: Controller.shared, store: Store.shared), name: name, size: NSSize(width: 1180, height: 820), appearance: mode == .srDark ? .darkAqua : .aqua)
        }
        Store.shared.prefs.appearance = .light
        print("Captured nine production-view screenshots with synthetic text only, including light and dark desk surfaces.")
        exit(0)
    } catch { print("Screenshot failed: \(error)"); exit(1) }
}
