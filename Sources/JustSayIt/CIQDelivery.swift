// Just Say It – Stefano Roman Gunness · MIT License
import AppKit
import Foundation

/// Makes sure every saved note reaches CollectivIQ: records each attempt, explains failures,
/// and resends owed notes by itself once the cause clears.
@MainActor
final class CIQDelivery: ObservableObject {
    static let shared = CIQDelivery()

    @Published private(set) var ledger: CIQLedger
    private let url: URL
    private var timer: Timer?

    private init() {
        url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("JustSayIt/ciq-delivery.json")
        ledger = CIQLedger.decode(try? Data(contentsOf: url))
    }

    func boot() {
        let t = Timer(timeInterval: 60, repeats: true) { _ in MainActor.assumeIsolated { CIQDelivery.shared.retryDue() } }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func save() {
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let d = try? JSONEncoder().encode(ledger) { try? d.write(to: url, options: .atomic) }
    }

    private var noteNames: [String] { NoteTaker.shared.saved.map { $0.url.lastPathComponent } }
    var owedCount: Int { ledger.owed(among: noteNames).count }
    var untriedCount: Int { ledger.untried(among: noteNames).count }
    var currentProblem: CIQFailure? {
        if !Store.shared.prefs.ciqEnabled { return owedCount + untriedCount > 0 ? .off : nil }
        return ledger.latestFailure(among: noteNames)
    }

    func markSent(_ note: String) { ledger.markSent(note, at: Date()); save() }
    func markUnverified(_ note: String) { ledger.markUnverified(note, at: Date()); save() }

    /// CollectivIQ shows the note in the Notetaker DDR: it's saved there, so this computer's copies go to the Trash.
    func markConfirmed(_ note: String) {
        ledger.markConfirmed(note, at: Date()); save()
        let base = NoteTaker.notesDir.appendingPathComponent(note).deletingPathExtension().path
        for path in [base + ".txt", base + ".md", base + " - Raw.txt", base + " - Smart.txt"] where FileManager.default.fileExists(atPath: path) {
            try? FileManager.default.trashItem(at: URL(fileURLWithPath: path), resultingItemURL: nil)
        }
        NoteTaker.shared.refreshSaved()
    }

    func markFailed(_ notes: [String], _ f: CIQFailure) {
        guard !notes.isEmpty else { return }
        for n in notes { ledger.markFailed(n, f, at: Date()) }
        save()
        let what = notes.count == 1 ? "A note wasn't sent to CollectivIQ" : "\(notes.count) notes weren't sent to CollectivIQ"
        CollectivIQ.notify(what, f.why + " " + f.fix)
        Controller.shared.overlay.show(.error(f.why))
    }

    /// Owed notes whose retry wait has passed, then older notes never sent, while nothing else is happening.
    /// Every note, old or new, ends up in the Notetaker DDR.
    func retryDue() {
        guard Store.shared.prefs.ciqEnabled, !busy else { return }
        let names = noteNames
        let batch = (ledger.due(among: names, now: Date()) + ledger.untried(among: names)).prefix(10)
        if !batch.isEmpty { send(Array(batch)) } else { send(Array(ledger.toConfirm(among: names).prefix(10)), checkOnly: true) }
    }

    /// "Send waiting notes now" and "Send older notes now": no waiting period.
    func sendOwedNow() { send(ledger.owed(among: noteNames)) }
    var unverifiedCount: Int { noteNames.filter { ledger.entries[$0]?.unverified != nil && !ledger.isConfirmed($0) }.count }
    /// "Resend unconfirmed notes": notes CollectivIQ didn't show; sending again may duplicate one that is there.
    func resendUnverified() {
        let names = noteNames.filter { ledger.entries[$0]?.unverified != nil && !ledger.isConfirmed($0) }
        for n in names { ledger.entries[n]?.unverified = nil; ledger.entries[n]?.sent = nil; ledger.entries[n]?.failure = .noResponse; ledger.entries[n]?.failedAt = .distantPast }
        save(); send(names)
    }
    func sendUntried() { send(ledger.untried(among: noteNames)) }

    private var busy: Bool { NoteTaker.shared.isBusy || Controller.shared.isDictating || CIQSender.shared.isBusy }

    private func send(_ names: [String], checkOnly: Bool = false) {
        // Never compete with a recording for attention or bandwidth; owed notes wait for the next idle retry.
        guard Store.shared.prefs.ciqEnabled, !names.isEmpty, !NoteTaker.shared.isRecording else { return }
        for name in names {
            let main = NoteTaker.notesDir.appendingPathComponent(name)
            let base = main.deletingPathExtension().path
            guard let full = try? String(contentsOf: main, encoding: .utf8) else { continue }
            let raw = (try? String(contentsOfFile: base + " - Raw.txt", encoding: .utf8)) ?? full
            CIQSender.shared.sendToNotetaker(raw: CollectivIQ.rawMessage(title: main.deletingPathExtension().lastPathComponent, raw: raw), note: name, checkOnly: checkOnly)
        }
    }
}
