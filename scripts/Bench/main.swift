// Just Say It – Stefano Roman Gunness · MIT License
// Developer-only benchmark of the text code that runs on every dictation and every note.
// Synthetic text only. Prints the results, so a speed-up that changes the output is caught.
// Run with: sh scripts/bench.sh   (Fast Anything: fast-anything scan --whole -- sh scripts/bench.sh)
import Foundation

@MainActor func bench() {
    let short = "um so I think we should uh meet on Tuesday no wait Wednesday at 3pm comma and you know send the the report to Laura full stop new line thanks"
    let long = Array(repeating: "the report is ready but um we need like two more days because legal has not approved the contract yet question mark please ask whether Friday works and also let the team know the budget review moved to next Thursday at ten", count: 4).joined(separator: " ")
    let fixes = (0..<43).map { Replacement(heard: "term\($0) heard", write: "Term\($0)") } + [Replacement(heard: "collective IQ", write: "CollectivIQ")]
    let vocabulary = (0..<60).map { "Word\($0)" } + ["CollectivIQ", "Laura"]
    let lines = ["Me: um so the report is ready but we need like two more days because legal has not approved the contract yet",
                 "Others: okay and uh when do you think the budget review can happen because we moved it to next Thursday at ten",
                 "Me: I will send the 48 updated numbers tomorrow morning before the call and you know we can go over them together"]
    var transcript = ""
    while transcript.count < 30_000 { transcript += lines[transcript.count / 110 % 3] + "\n" }
    let screen = Array(repeating: "From Laura Bianchi To Stefano Roman Gunness Subject Budget Review for CollectivIQ and DineSight on Thursday", count: 30).joined(separator: "\n")

    var checksum = 0
    func note(_ s: String) { checksum = checksum &* 31 &+ s.utf8.reduce(0) { $0 &* 131 &+ Int($1) } }
    let start = Date()
    for _ in 0..<400 {
        // One dictation: rules, learned fixes, the checks on the AI result, the join with the text box.
        for said in [short, long] {
            let ruled = TextBrain.applyReplacements(TextBrain.ruleClean(said), fixes, vocabulary: [])
            let out = TextBrain.applyReplacements(ruled, fixes, vocabulary: vocabulary)
            let body = ScribeRules.bodyOnly(out, dictated: said, context: screen)
            _ = TextBrain.keepsMeaning(body, said)
            _ = ScribeRules.addsContent(body, said: said)
            _ = ScribeRules.stripInstruction("tell Laura " + said)
            note(TextBrain.fitToCursor(body, before: "Hello Laura, "))
        }
    }
    for _ in 0..<40 {
        // One meeting note: split into chunks and check each cleaned chunk kept its detail.
        let chunks = TextBrain.transcriptChunks(transcript, limit: 2400)
        for c in chunks { _ = TextBrain.keepsDetail(c, c) }
        note(String(chunks.count))
    }
    print("checksum \(checksum)")
    FileHandle.standardError.write(Data(String(format: "%.0f ms\n", Date().timeIntervalSince(start) * 1000).utf8))
}
MainActor.assumeIsolated { bench() }
