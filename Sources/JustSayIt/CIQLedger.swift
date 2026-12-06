// Just Say It – Stefano Roman Gunness · MIT License
import Foundation

/// Why a note did not reach CollectivIQ, in words a person can act on.
enum CIQFailure: String, Codable, CaseIterable {
    case off, signedOut, offline, noResponse, couldNotStart, noNotetaker

    var why: String {
        switch self {
        case .off: "Sending to CollectivIQ is turned off."
        case .signedOut: "You're signed out of CollectivIQ."
        case .offline: "CollectivIQ couldn't be reached. You may be offline."
        case .noResponse: "CollectivIQ didn't respond in time."
        case .couldNotStart: "The CollectivIQ window couldn't start."
        case .noNotetaker: "No Notetaker DDR was found in your CollectivIQ account."
        }
    }

    var fix: String {
        switch self {
        case .off: "Turn on \u{201C}Send every note to CollectivIQ automatically\u{201D} in CollectivIQ settings."
        case .signedOut: "Click \u{201C}Sign in to CollectivIQ\u{201D} and sign in, then click \u{201C}Send waiting notes now\u{201D}. Otherwise Just Say It retries by itself within 15 minutes."
        case .offline: "Check your internet connection. Just Say It retries by itself every few minutes."
        case .noResponse: "Just Say It retries by itself. If it keeps happening, click \u{201C}Open CollectivIQ\u{201D} to check the site."
        case .couldNotStart: "Quit and reopen Just Say It, then click \u{201C}Send waiting notes now\u{201D}."
        case .noNotetaker: "Create a DDR called Notetaker in CollectivIQ Direct Messages, or type your DDR's exact name in \u{201C}Notetaker DDR name\u{201D}. Then click \u{201C}Send waiting notes now\u{201D}. Notes never go anywhere else."
        }
    }

    /// Seconds before an automatic retry. Signing in needs a person, so it waits longest.
    var retryAfter: TimeInterval {
        switch self {
        case .off: 0   // retries run only while sending is on, so these go out as soon as it's turned on
        case .signedOut, .noNotetaker: 900
        case .offline, .noResponse: 300
        case .couldNotStart: 600
        }
    }
}

/// Remembers, per saved note file, whether CollectivIQ received it. Stored on this Mac only.
struct CIQLedger: Codable, Equatable {
    struct Entry: Codable, Equatable {
        /// Send was pressed in CollectivIQ.
        var sent: Date?
        /// The message was seen in the Notetaker DDR conversation, so the local copy can go.
        var confirmed: Date?
        var failure: CIQFailure?
        var failedAt: Date?
        /// Sent but never seen in the conversation; not resent automatically.
        var unverified: Date?
    }
    var entries: [String: Entry] = [:]

    static func decode(_ data: Data?) -> CIQLedger {
        guard let data, let l = try? JSONDecoder().decode(CIQLedger.self, from: data) else { return CIQLedger() }
        return l
    }

    mutating func markSent(_ note: String, at d: Date) { entries[note] = Entry(sent: d, confirmed: entries[note]?.confirmed) }
    mutating func markConfirmed(_ note: String, at d: Date) { entries[note] = Entry(sent: entries[note]?.sent ?? d, confirmed: d) }
    mutating func markUnverified(_ note: String, at d: Date) { entries[note, default: Entry(sent: d)].unverified = d }
    mutating func markFailed(_ note: String, _ f: CIQFailure, at d: Date) {
        guard entries[note]?.sent == nil else { return }
        entries[note] = Entry(sent: nil, failure: f, failedAt: d)
    }

    func isSent(_ note: String) -> Bool { entries[note]?.sent != nil }
    func isConfirmed(_ note: String) -> Bool { entries[note]?.confirmed != nil }
    /// Sent before saving was confirmed (older versions): checked once, and resent only if not found.
    func toConfirm(among notes: [String]) -> [String] {
        notes.filter { if let e = entries[$0] { return e.sent != nil && e.confirmed == nil && e.unverified == nil }; return false }
    }
    /// Tried and not confirmed: these are owed and retried automatically.
    func owed(among notes: [String]) -> [String] { notes.filter { entries[$0] != nil && entries[$0]?.sent == nil } }
    /// Never tried (saved before this feature, or while sending was off).
    func untried(among notes: [String]) -> [String] { notes.filter { entries[$0] == nil } }

    /// The most recent failure among owed notes, which is what the person needs to fix.
    func latestFailure(among notes: [String]) -> CIQFailure? {
        owed(among: notes).compactMap { entries[$0] }.max { ($0.failedAt ?? .distantPast) < ($1.failedAt ?? .distantPast) }?.failure
    }

    /// Owed notes whose retry wait has passed.
    func due(among notes: [String], now: Date) -> [String] {
        owed(among: notes).filter { n in
            guard let e = entries[n], let f = e.failure, let at = e.failedAt else { return true }
            return now.timeIntervalSince(at) >= f.retryAfter
        }
    }
}
