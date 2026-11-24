// Just Say It – Stefano Roman Gunness · MIT License
import Foundation

/// Readiness belongs to a particular language selection, not just to a successful old download.
struct SpeechSetupState {
    enum Phase { case idle, preparing, ready, failed }
    private(set) var phase: Phase = .idle
    private(set) var languages: [String] = []

    var isPreparing: Bool { phase == .preparing }
    func isReady(for selection: [String]) -> Bool { phase == .ready && languages == selection }

    @discardableResult
    mutating func begin(_ selection: [String]) -> Bool {
        guard !isPreparing else { return false }
        languages = selection
        phase = .preparing
        return true
    }

    /// False means the selection changed while preparing; the caller must prepare the new one.
    @discardableResult
    mutating func complete(_ selection: [String], current: [String], succeeded: Bool) -> Bool {
        guard phase == .preparing, languages == selection else { return false }
        guard selection == current else { phase = .idle; languages = []; return false }
        phase = succeeded ? .ready : .failed
        return true
    }
}
