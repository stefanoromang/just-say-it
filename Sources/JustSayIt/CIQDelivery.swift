// Just Say It – Stefano Roman Gunness · MIT License
import AppKit
import Foundation

/// Makes sure every saved note reaches CollectivIQ: records each attempt, explains failures,
/// and resends owed notes by itself once the cause clears.
@MainActor
final class CIQDelivery: ObservableObject {
    static let shared = CIQDelivery()

    @Published private(set) var ledger: CIQLedger
    /// The "send older notes" confirmation is showing.
    @Published var confirmOlder = false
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

    func markFailed(_ notes: [String], _ f: CIQFailure) {
        guard !notes.isEmpty else { return }
        for n in notes { ledger.markFailed(n, f, at: Date()) }
        save()
        let what = notes.count == 1 ? "A note wasn't sent to CollectivIQ" : "\(notes.count) notes weren't sent to CollectivIQ"
        CollectivIQ.notify(what, f.why + " " + f.fix)
        Controller.shared.overlay.show(.error(f.why))
    }

    /// Owed notes whose retry wait has passed, sent while nothing else is happening.
    func retryDue() {
        guard Store.shared.prefs.ciqEnabled, !busy else { return }
        send(Array(ledger.due(among: noteNames, now: Date()).prefix(10)))
    }

    /// "Send waiting notes now" and "Send older notes": no waiting period.
    func sendOwedNow() { send(ledger.owed(among: noteNames)) }
    func sendUntried() { send(ledger.untried(among: noteNames)) }

    private var busy: Bool { NoteTaker.shared.isBusy || Controller.shared.isDictating || CIQSender.shared.isBusy }

    private func send(_ names: [String]) {
        // Never compete with a recording for attention or bandwidth; owed notes wait for the next idle retry.
        guard Store.shared.prefs.ciqEnabled, !names.isEmpty, !NoteTaker.shared.isRecording else { return }
        for name in names {
            let main = NoteTaker.notesDir.appendingPathComponent(name)
            let base = main.deletingPathExtension().path
            guard let full = try? String(contentsOf: main, encoding: .utf8) else { continue }
            let raw = (try? String(contentsOfFile: base + " - Raw.txt", encoding: .utf8)) ?? full
            let smart = (try? String(contentsOfFile: base + " - Smart.txt", encoding: .utf8)) ?? full
            let title = main.deletingPathExtension().lastPathComponent
            CIQSender.shared.sendRouted(raw: CollectivIQ.rawMessage(title: title, raw: raw),
                                        ai: CollectivIQ.message(prompt: Store.shared.prefs.ciqPrompt, title: title, transcript: smart),
                                        note: name)
        }
    }
}
