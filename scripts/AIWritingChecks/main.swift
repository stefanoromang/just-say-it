import Foundation

Task { @MainActor in
    guard TextBrain.aiAvailable else { print("SKIP: Apple Intelligence is not available on this Mac."); exit(2) }
    let context = CaptureContext()
    let raw = "the report is ready but we need two more days because legal has not approved the contract please ask whether Friday works"
    let stale = "Hi Stefano, the report is ready. Best regards, Laura."
    let results: [(String, String?)] = [
        ("dictation cleanup", await TextBrain.polish(raw, ctx: context, tone: .professional, custom: nil, vocabulary: [], style: stale)),
        ("enhanced writing", await TextBrain.scribe("tell Laura " + raw, ctx: context, tone: .formal, custom: nil, style: stale)),
        ("Spanish enhanced writing", await TextBrain.scribe("dile a Laura que el informe está listo pero necesitamos dos días más porque falta la aprobación del contrato", ctx: context, tone: .professional, custom: nil)),
        ("translation", await TextBrain.editSelection("The report is ready. We need two more days.", instruction: "Translate this to Spanish", ctx: context, tone: .professional)),
        ("rewrite", await TextBrain.rewrite("The report is ready but we need two more days because Legal has not approved the contract.", style: .formal)),
        ("preserve content name", await TextBrain.polish("Laura will send the report on Friday", ctx: context, tone: .professional, custom: nil, vocabulary: []))
    ]
    // Dictations that used to grow extra content. Each must come back faithful, or be rejected (nil:
    // the app then types the speaker's own words).
    let faithfulCases = [
        "opinion on this",
        "every single email related to",
        "um so I think the the dining alliance representative is confused about the rebate",
        "the main point of contact information first name last name email phone number",
        "cuando hice la compra no me percaté de que esta es una suscripción mensual",
        "can I just unplug it",
    ]
    var failed = 0
    for (name, result) in results {
        guard let result, !result.isEmpty else { print("FAIL \(name): no output"); failed += 1; continue }
        let forbidden = result.range(of: #"(?i)^(?:(?:hi|dear|hello|hola|estimad[oa])\b|(?:stefano|laura)\s*[:,—–-])"#, options: .regularExpression) != nil
        let bad = forbidden || (name == "preserve content name" && !result.contains("Laura"))
        if bad { failed += 1 }
        print("\(bad ? "FAIL" : "PASS") \(name): \(result)")
    }
    for said in faithfulCases {
        let out = await TextBrain.polish(said, ctx: context, tone: .formal, custom: nil, vocabulary: [])
        let bad = out.map { ScribeRules.addsContent($0, said: said) || $0.contains("Stefano") || $0.contains("Laura") } ?? false
        if bad { failed += 1 }
        print("\(bad ? "FAIL" : "PASS") faithful \"\(said)\": \(out ?? "(rejected → speaker's own words)")")
    }
    print("Real Apple writing checks: \(results.count + faithfulCases.count - failed)/\(results.count + faithfulCases.count) passed")
    exit(failed == 0 ? 0 : 1)
}
RunLoop.main.run()
