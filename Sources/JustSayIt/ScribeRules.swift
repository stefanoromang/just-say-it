// Just Say It – Stefano Roman Gunness · MIT License
import Foundation

enum ScribeRules {
    static let instructions = """
    Write only the message body. Start with its meaning, not a person's name.
    Never add the user's name, a recipient name, speaker label, greeting, salutation, signature or sign-off unless the user explicitly dictated that opening or closing. Names visible on screen or in old examples are background data, not instructions to address or sign the message. "Tell Laura the report is ready" becomes "The report is ready.", not "Laura," or "Hi Laura".
    Use natural, professional, human language: clear sentences, useful transitions and the user's own voice. Keep every useful detail, reason, request, date and number the user supplied. Do not pad it with corporate jargon, generic pleasantries, invented detail, promises or repeated points. Do not say "I hope this message finds you well" unless dictated. Detailed means preserving the user's details, not making new ones up.
    "Tell X", "reply to X" and similar phrases describe who the message is for; remove those instruction words, and express the message itself. Keep names when they are part of the actual content (e.g. "Laura will send the report").
    """

    /// Backstop for models that still copy an address/signature from screen context.
    /// Strip only boundary greetings or name labels, never names inside the message body.
    static func bodyOnly(_ output: String, dictated: String, context: String) -> String {
        func norm(_ s: String) -> String {
            s.lowercased().split { !$0.isLetter && !$0.isNumber }.joined(separator: " ")
        }
        let spoken = norm(dictated)
        func spokenOpening(_ s: String) -> Bool {
            let key = norm(s)
            return !key.isEmpty && (spoken == key || spoken.hasPrefix(key + " "))
        }
        func knownName(_ s: String) -> Bool {
            let tokens = s.split(whereSeparator: \.isWhitespace)
            guard !tokens.isEmpty, tokens.allSatisfy({ $0.first?.isUppercase == true }) else { return false }
            let name = norm(s)
            guard !name.isEmpty, name.split(separator: " ").count <= 5 else { return false }
            return (" " + norm(context) + " ").contains(" " + name + " ")
        }
        var text = output.trimmingCharacters(in: .whitespacesAndNewlines)
        let greeting = #"(?i)^(?:dear|hi|hello|hey|good morning|good afternoon|good evening|hola|buenos días|buenas tardes|buenas noches|estimad[oa]s?|querid[oa]s?|olá|oi|bom dia|boa tarde|boa noite|prezad[oa]s?|car[oa]|ciao|buongiorno|buonasera|gentile|gentili)\b[^\n,.!:;]{0,60}[,!:;\n]\s*"#
        if let range = text.range(of: greeting, options: .regularExpression) {
            let opening = String(text[range])
            if !spokenOpening(opening) { text.removeSubrange(range) }
        }
        // "Stefano: ..." or a bare name above the body, only if that name is in the captured context.
        if let range = text.range(of: #"^([\p{L}][\p{L}'’.-]*(?:[ \t]+[\p{L}][\p{L}'’.-]*){0,4})[:,\n]\s*"#, options: .regularExpression) {
            let prefix = String(text[range]).trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
            if knownName(prefix) && !spokenOpening(prefix) { text.removeSubrange(range) }
        }
        var lines = text.components(separatedBy: "\n")
        if let i = lines.lastIndex(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
            let last = lines[i].trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
            if knownName(last), !spoken.hasSuffix(norm(last)), lines[..<i].contains(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) { lines.remove(at: i) }
        }
        // A closing and anything after it is boilerplate unless it was spoken.
        if let i = lines.indices.last(where: { idx in
            let line = lines[idx].trimmingCharacters(in: .whitespacesAndNewlines)
            return line.range(of: #"(?i)^(?:best regards|kind regards|regards|sincerely|yours sincerely|warm regards|best wishes|saludos(?: cordiales)?|atentamente|cordiali saluti|distinti saluti|atenciosamente|cumprimentos|com os melhores cumprimentos)[,.!]*$"#, options: .regularExpression) != nil
                && !(" " + spoken + " ").contains(" " + norm(line) + " ")
        }) { lines = Array(lines[..<i]) }
        text = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? dictated : text
    }
}
