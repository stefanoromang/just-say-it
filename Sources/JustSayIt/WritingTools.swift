// Just Say It – Stefano Roman Gunness · MIT License
import Foundation

enum WritingAction: String, CaseIterable, Identifiable {
    case whitespace, quotes, joinLines, bullets, numbered, checklist, deduplicate, timestamps
    var id: String { rawValue }
    var label: String {
        switch self {
        case .whitespace: "Clean spacing"
        case .quotes: "Straighten quotes"
        case .joinLines: "Join lines"
        case .bullets: "Bullet list"
        case .numbered: "Numbered list"
        case .checklist: "Task checklist"
        case .deduplicate: "Remove repeated lines"
        case .timestamps: "Remove timestamps"
        }
    }
}

/// Explicit local text tools: never run on a recording or a saved note without a user action.
enum WritingTools {
    static func apply(_ action: WritingAction, to text: String) -> String {
        let lines = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
        switch action {
        case .whitespace:
            return lines.map { $0.replacingOccurrences(of: #"[ \t]+"#, with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces) }.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        case .quotes:
            return text.replacingOccurrences(of: "“", with: "\"").replacingOccurrences(of: "”", with: "\"").replacingOccurrences(of: "‘", with: "'").replacingOccurrences(of: "’", with: "'")
        case .joinLines:
            return lines.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " ")
        case .bullets, .numbered, .checklist:
            let content = lines.map { $0.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: #"^(?:[-*•]\s+(?:\[[ xX]\]\s*)?|\d+[.)]\s+)"#, with: "", options: .regularExpression) }.filter { !$0.isEmpty }
            return content.enumerated().map { i, line in
                (action == .numbered ? "\(i + 1). " : action == .checklist ? "- [ ] " : "- ") + line
            }.joined(separator: "\n")
        case .deduplicate:
            var out: [String] = []
            for line in lines where out.last != line { out.append(line) }
            return out.joined(separator: "\n")
        case .timestamps:
            return lines.map { $0.replacingOccurrences(of: #"^\s*(?:\[(?:\d{1,2}:)?\d{1,2}:\d{2}(?:[.,]\d+)?\]|(?:\d{1,2}:)?\d{1,2}:\d{2}(?:[.,]\d+)?)\s+"#, with: "", options: .regularExpression) }.joined(separator: "\n")
        }
    }

    static func occurrences(_ query: String, in text: String, caseSensitive: Bool) -> Int {
        guard !query.isEmpty else { return 0 }
        let expression = try! NSRegularExpression(pattern: NSRegularExpression.escapedPattern(for: query), options: caseSensitive ? [] : [.caseInsensitive])
        return expression.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text))
    }

    static func replacing(_ query: String, with replacement: String, in text: String, caseSensitive: Bool) -> String {
        guard !query.isEmpty else { return text }
        return text.replacingOccurrences(of: query, with: replacement, options: caseSensitive ? [.literal] : [.literal, .caseInsensitive])
    }
}

enum NoteSort: String, Codable, CaseIterable, Identifiable {
    case newest, oldest, title
    var id: String { rawValue }
    var label: String { self == .newest ? "Newest first" : self == .oldest ? "Oldest first" : "Title A–Z" }
}
