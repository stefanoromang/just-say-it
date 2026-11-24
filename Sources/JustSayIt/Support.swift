// Just Say It – Stefano Roman Gunness · MIT License
import AppKit
import SwiftUI

@MainActor
enum Support {
    static func report() -> String {
        let c = Controller.shared, p = Store.shared.prefs
        return """
        Just Say It \(Updater.shared.current) · macOS
        OS: \(ProcessInfo.processInfo.operatingSystemVersionString)
        Microphone permission: \(c.micGranted)
        Accessibility permission: \(c.axGranted)
        Screen permission: \(c.screenGranted)
        Speech ready: \(c.modelReady)
        Local AI available: \(TextBrain.aiAvailable)
        Languages: \(p.spokenLanguages.joined(separator: ", "))
        Dictation key: \(p.hotkey.label) (right-hand key)
        Updates enabled: \(p.checkForUpdates)
        Appearance: \(p.appearance.rawValue) / \(p.palette.rawValue)
        No transcript, account details, screen contents or file paths included.
        """
    }
    static func copyReport() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(report(), forType: .string)
    }
    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("JustSayIt")
    }
}

struct SupportSettings: View {
    @ObservedObject var c: Controller
    @ObservedObject var store: Store
    var body: some View {
        Section("Setup & support") {
            Label("Dictation: hold \(store.prefs.hotkey.label) · add Shift for Scribe", systemImage: "keyboard")
            Label(c.modelReady ? "Speech ready for offline use" : "Speech model needs attention", systemImage: c.modelReady ? "checkmark.circle" : "exclamationmark.circle")
            Label(TextBrain.aiAvailable ? "Local AI ready" : "Apple Intelligence is unavailable; raw dictation still works", systemImage: "sparkles")
            HStack {
                Button("Retry speech setup") { Task { await c.prepareModel() } }.disabled(c.modelPreparing)
                Button("Copy diagnostics") { Support.copyReport() }
                Button("Open support folder") { NSWorkspace.shared.open(Support.folder) }
            }
            Text("Diagnostics exclude transcripts, account data and screen content. Permission and managed-device restrictions must be resolved through macOS settings or your IT team.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}
