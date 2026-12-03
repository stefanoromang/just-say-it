// Just Say It – created by Stefano Roman Gunness
// MIT License · https://github.com/stefanoromang/just-say-it

import Foundation

/// The CollectivIQ sending rule (kept separate so it can be tested).
enum CiqRoute {
    /// Where a message goes: a new CIQ chat, a DDR's direct-message chat, or decided by the
    /// sending rule once CollectivIQ is open (see `route`).
    enum Destination: Equatable { case chat, ddr(String), auto }

    /// Models that answer in CIQ Chat when the notes go there.
    static let chatModels = ["Gemini", "Nemotron"]

    /// Every note goes to the Notetaker DDR, raw, exactly as heard. There is no fallback:
    /// without that DDR the note waits (and says why) instead of going somewhere else.
    enum Route: Equatable {
        case notetaker(String), missing

        /// Reads the result of the `routeScript` check ("route:notetaker:<name>" or "route:missing").
        static func parse(_ r: String) -> Route? {
            if r == "route:missing" { return .missing }
            if r.hasPrefix("route:notetaker:") { return .notetaker(String(r.dropFirst("route:notetaker:".count))) }
            return nil
        }

        var label: String {
            switch self {
            case .notetaker(let n): "the raw transcript to your \(n) DDR"
            case .missing: "nothing: no Notetaker DDR was found"
            }
        }
    }

    /// The DDR name to look for; an empty setting means "Notetaker".
    static func notetakerName(_ setting: String) -> String {
        let n = setting.trimmingCharacters(in: .whitespacesAndNewlines)
        return n.isEmpty ? "Notetaker" : n
    }
}
