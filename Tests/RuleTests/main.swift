// Just Say It – created by Stefano Roman Gunness
// MIT License · https://github.com/stefanoromang/just-say-it
//
// Self-checking tests for the Mac text cleanup rules (no XCTest needed).
// Run with:  swift run RuleTests

import Foundation
import AppKit
import SwiftUI

var failures = 0
var passed = 0

@MainActor func check(_ name: String, _ actual: String, _ expected: String) {
    if actual == expected { passed += 1 } else {
        failures += 1
        print("✗ \(name)\n   expected: \(expected.debugDescription)\n   actual:   \(actual.debugDescription)")
    }
}

@MainActor func check(_ name: String, _ cond: Bool) {
    if cond { passed += 1 } else { failures += 1; print("✗ \(name)") }
}

@MainActor func run() {
    check("fillers", TextBrain.ruleClean("um so I think we should uh meet tomorrow"), "So I think we should meet tomorrow")
    check("like filler", TextBrain.ruleClean("I was like, going to the store"), "I was going to the store")
    check("you know", TextBrain.ruleClean("you know it works"), "It works")
    check("repeats", TextBrain.ruleClean("the the report is ready"), "The report is ready")
    check("scratch that", TextBrain.ruleClean("send it friday. scratch that. send it Monday"), "Send it Monday")
    check("scratch that at start", TextBrain.ruleClean("scratch that hello there"), "Hello there")
    check("spoken punctuation", TextBrain.ruleClean("hello comma how are you question mark"), "Hello, how are you?")
    check("new line", TextBrain.ruleClean("first line new line second line"), "First line\nSecond line")
    check("new paragraph", TextBrain.ruleClean("intro new paragraph body"), "Intro\n\nBody")
    check("capitalize", TextBrain.capitalizeSentences("one. two! three?"), "One. Two! Three?")

    let reps = [Replacement(heard: "cloud code", write: "Claude Code")]
    check("replacements", TextBrain.applyReplacements("i use cloud code and kubernetes", reps, vocabulary: ["Kubernetes"]),
          "i use Claude Code and Kubernetes")
    check("replacement $", TextBrain.applyReplacements("the price is fine", [Replacement(heard: "price", write: "$5")], vocabulary: []),
          "the $5 is fine")

    let sn = [Snippet(trigger: "my address", text: "1 Main St")]
    let (whole, isWhole) = TextBrain.expandSnippets("My address.", sn)
    check("whole snippet", whole, "1 Main St")
    check("whole snippet flag", isWhole)
    let (inline, inlineWhole) = TextBrain.expandSnippets("here it is insert my link thanks", [Snippet(trigger: "my link", text: "https://x.y")])
    check("inline snippet", inline, "here it is https://x.y thanks")
    check("inline snippet flag", !inlineWhole)

    // Speed guard: text patterns are built once and reused. Rebuilding them each time made this 4x slower.
    check("patterns are compiled once and reused", TextBrain.regex("[ \\t]+") === TextBrain.regex("[ \\t]+") && TextBrain.regex("(") == nil)
    check("reused patterns give the same text", TextBrain.replacing("a  b   c", "[ \\t]+", " ") == "a b c" && TextBrain.matches("say it in Spanish", #"(?i)\bspanish\b"#) && !TextBrain.matches("hello", #"\d"#))
    do {
        let said = "um so I think we should uh meet on Tuesday no wait Wednesday at 3pm comma and you know send the the report to Laura full stop"
        let started = Date()
        for _ in 0..<200 { _ = TextBrain.ruleClean(said) }
        check("200 dictation cleanups finish well under a second", Date().timeIntervalSince(started) < 1.0)
    }
    check("edit command", TextBrain.looksLikeEditCommand("make this shorter"))
    check("not edit command", !TextBrain.looksLikeEditCommand("I will be there at noon"))
    check("keepsMeaning rejects answer", !TextBrain.keepsMeaning("Paris", "What's the capital of France"))
    check("keepsMeaning accepts cleanup", TextBrain.keepsMeaning("I think we should meet on Wednesday at 3 PM.",
                                                                 "I think we should meet on Tuesday no wait Wednesday at 3pm"))
    check("placeholders", TextBrain.removePlaceholders("Hi John,\n\nThanks!\n\nBest regards,\n[Your Name]"),
          "Hi John,\n\nThanks!\n\nBest regards,")
    check("fit after sentence", TextBrain.fitToCursor("Thanks a lot.", before: "Great talking to you. "), "Thanks a lot.")
    check("fit mid sentence", TextBrain.fitToCursor("Thanks a lot.", before: "I wanted to say"), " thanks a lot.")
    check("fit keeps I", TextBrain.fitToCursor("I agree.", before: "Well"), " I agree.")
    check("fit empty", TextBrain.fitToCursor("Hello.", before: nil), "Hello.")

    // Meeting links
    check("zoom link", MeetingLinks.find(in: ["Join: https://us06web.zoom.us/j/81234567890?pwd=AbC1.1 ID 812"])?.platform == .zoom)
    check("meet link", MeetingLinks.find(in: ["https://meet.google.com/abc-defg-hij"])?.platform == .meet)
    check("teams link", MeetingLinks.find(in: ["<https://teams.microsoft.com/l/meetup-join/19%3ameeting_X%40thread.v2/0?context=%7b%7d>"])?.platform == .teams)
    check("no link", MeetingLinks.find(in: ["Lunch at noon", "https://docs.google.com/x"]) == nil)
    check("zoom app url", MeetingLinks.appURL(for: MeetingLinks.find(in: ["https://zoom.us/j/123?pwd=x"])!).absoluteString,
          "zoommtg://zoom.us/join?action=join&confno=123&pwd=x")

    // Update version comparison
    check("1.6 > 1.5", Updater.isNewer("1.6", than: "1.5"))
    check("1.10 > 1.9", Updater.isNewer("v1.10", than: "1.9"))
    check("1.5 == 1.5.0", !Updater.isNewer("1.5.0", than: "1.5"))
    check("1.4 < 1.5", !Updater.isNewer("1.4", than: "1.5"))
    // The story shown in the app must parse into exactly three steps and match the README word for word.
    let storyURL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../assets/story.txt")
    let storyText = (try? String(contentsOf: storyURL, encoding: .utf8)) ?? ""
    let story = Story.parse(storyText)
    check("Founder story parses into three steps", story?.steps.count == 3 && story?.steps.map(\.number) == ["1", "2", "3"])
    check("Broken story is rejected, not half-shown", Story.parse("Title\nSub\n1|only two fields\nGo") == nil)
    let readme = (try? String(contentsOf: storyURL.deletingLastPathComponent().appendingPathComponent("../README.md"), encoding: .utf8)) ?? ""
    if let story {
        check("README story title", readme.contains("## " + story.title))
        for s in story.steps { check("README story step \(s.number)", readme.contains("### \(s.number). \(s.headline)") && readme.contains(s.body) && readme.contains("**\(s.tagline)**")) }
        check("README story call to action", readme.contains(story.callToAction))
    }
    // CollectivIQ delivery record: nothing owed is lost, nothing sent is resent, every failure explains itself.
    var led = CIQLedger()
    let t0 = Date(timeIntervalSince1970: 1_000_000)
    let notesList = ["a.txt", "b.txt", "c.txt", "d.txt"]
    led.markSent("a.txt", at: t0)
    led.markFailed("b.txt", .offline, at: t0)
    led.markFailed("c.txt", .signedOut, at: t0)
    check("Delivery: owed = failed, not sent", led.owed(among: notesList) == ["b.txt", "c.txt"])
    check("Delivery: untried counted separately", led.untried(among: notesList) == ["d.txt"])
    led.markFailed("a.txt", .noResponse, at: t0)
    check("Delivery: a sent note never becomes owed again", led.isSent("a.txt") && !led.owed(among: notesList).contains("a.txt"))
    check("Delivery: offline retries before sign-in", led.due(among: notesList, now: t0.addingTimeInterval(301)) == ["b.txt"])
    check("Delivery: sign-in retried after its longer wait", led.due(among: notesList, now: t0.addingTimeInterval(901)) == ["b.txt", "c.txt"])
    check("Delivery: latest failure is what to fix", { var l = led; l.markFailed("b.txt", .noResponse, at: t0.addingTimeInterval(50)); return l.latestFailure(among: notesList) == .noResponse }())
    led.markSent("b.txt", at: t0); led.markSent("c.txt", at: t0)
    check("Delivery: nothing owed once all sent", led.owed(among: notesList).isEmpty && led.latestFailure(among: notesList) == nil)
    check("Delivery: record survives save and load", CIQLedger.decode(try? JSONEncoder().encode(led)) == led)
    check("Delivery: corrupt record loads empty", CIQLedger.decode(Data("not json".utf8)).entries.isEmpty && CIQLedger.decode(nil).entries.isEmpty)
    check("Delivery: notes saved while off go out once turned on", { var l = CIQLedger(); l.markFailed("x.txt", .off, at: t0); return l.due(among: ["x.txt"], now: t0) == ["x.txt"] }())
    do {
        var l = CIQLedger()
        l.markSent("s.txt", at: t0)
        check("Saved: sent but not yet seen is not confirmed", !l.isConfirmed("s.txt") && l.toConfirm(among: ["s.txt"]) == ["s.txt"])
        l.markConfirmed("s.txt", at: t0)
        check("Saved: seen in the DDR is confirmed and keeps its send time", l.isConfirmed("s.txt") && l.isSent("s.txt") && l.toConfirm(among: ["s.txt"]).isEmpty)
        l.markSent("u.txt", at: t0); l.markUnverified("u.txt", at: t0)
        check("Saved: unverified is never checked or resent automatically", l.toConfirm(among: ["u.txt"]).isEmpty && l.owed(among: ["u.txt"]).isEmpty && !l.isConfirmed("u.txt"))
        check("Saved: old records without confirmation still load", CIQLedger.decode(Data(#"{"entries":{"a.txt":{"sent":1}}}"#.utf8)).toConfirm(among: ["a.txt"]) == ["a.txt"])
        let ciqSource = (try? String(contentsOf: storyURL.deletingLastPathComponent().appendingPathComponent("../Sources/JustSayIt/CollectivIQ.swift"), encoding: .utf8)) ?? ""
        check("Saved: page script confirms by the note's unique first line and never resends a check", ciqSource.contains("return 'confirmed'") && ciqSource.contains("if (checkOnly)") && ciqSource.contains("already there: never send twice"))
    }
    for f in CIQFailure.allCases { check("Delivery: \(f.rawValue) explains why and how to fix", !f.why.isEmpty && f.fix.count > 20 && f.retryAfter >= 0) }
    check("Update preflight allows source install", UpdatePreflight.blocker(hasBuildTools: true, installFolderWritable: true) == nil)
    check("Update preflight explains missing build tools", UpdatePreflight.blocker(hasBuildTools: false, installFolderWritable: true)?.contains("Command Line Tools") == true)
    check("Update preflight explains protected folder", UpdatePreflight.blocker(hasBuildTools: true, installFolderWritable: false)?.contains("Mac package") == true)

    // CollectivIQ message
    check("ciq message", CollectivIQ.message(prompt: " Recap this. ", title: "Weekly sync", transcript: "Me: hi"),
          "Recap this.\n\nMeeting: Weekly sync\n\nMe: hi")
    check("ciq default prompt", CollectivIQ.message(prompt: "", title: nil, transcript: "x") == ciqStandardPrompt + "\n\nx")
    check("ciq prompt ends with information marker", ciqStandardPrompt.hasSuffix("- HERE IS THE INFORMATION :"))

    // Call apps: every service is recognised from its app, web address or window title
    let natives: [(String, String)] = [
        ("com.microsoft.teams2", "teams"), ("com.microsoft.teams2.modulehost", "teams"), ("us.zoom.xos", "zoom"),
        ("com.apple.FaceTime", "facetime"), ("com.cisco.webexmeetingsapp", "webex"), ("com.webex.meetingmanager", "webex"),
        ("com.tinyspeck.slackmacgap", "slack"), ("com.hnc.Discord", "discord"), ("com.skype.skype", "skype"),
        ("com.whereby.app", "whereby"), ("org.jitsi.jitsi-meet", "jitsi"), ("com.ringcentral.glip", "ringcentral"),
        ("com.ringcentral.video", "ringcentral"), ("com.logmein.GoToMeeting", "goto"), ("com.zoho.meeting", "zoho"),
        ("org.whispersystems.signal-desktop", "signal"), ("net.whatsapp.WhatsApp", "whatsapp"), ("ru.keepcoder.Telegram", "telegram"),
    ]
    for (bundle, id) in natives {
        if case .native(let svc)? = CallApps.kind(bundleID: bundle) { check("app \(bundle)", svc.id == id) } else { check("app \(bundle)", false) }
    }
    check("chrome is a browser", CallApps.kind(bundleID: "com.google.Chrome.helper") == .browser("Google Chrome"))
    check("music is not a call", CallApps.kind(bundleID: "com.apple.Music") == nil)
    let urls: [(String, String?)] = [
        ("https://meet.google.com/abc-defg-hij?authuser=0", "meet"), ("https://meet.google.com/landing", nil),
        ("https://teams.microsoft.com/v2/", "teams"), ("https://app.zoom.us/wc/81234567890/join", "zoom"),
        ("https://acme.webex.com/meet/jdoe", "webex"), ("https://app.slack.com/huddle/T123/C456", "slack"),
        ("https://whereby.com/stefano-room", "whereby"), ("https://meet.jit.si/MyStandup", "jitsi"),
        ("https://v.ringcentral.com/join/123", "ringcentral"), ("https://app.goto.com/meeting/123456789", "goto"),
        ("https://meeting.zoho.com/meeting/join", "zoho"), ("https://facetime.apple.com/join#v=1&p=abc", "facetime"),
        ("https://web.skype.com/", "skype"), ("https://discord.com/channels/123/456", "discord"),
        ("https://mail.google.com/mail/u/0/", nil), ("https://www.youtube.com/watch?v=x", nil),
    ]
    for (u, id) in urls { check("url \(u)", CallApps.service(forURL: u)?.id == id) }
    check("meet title", CallApps.service(forTitle: "Meet - abc-defg-hij - Google Chrome")?.id == "meet")
    check("jitsi title not meet", CallApps.service(forTitle: "MyStandup | Jitsi Meet - Google Chrome")?.id == "jitsi")
    check("gmail title", CallApps.service(forTitle: "Inbox - Gmail - Google Chrome") == nil)
    check("16 call apps", CallApps.services.count >= 16)

    // Mixed languages: real word timings/confidences from an English → Spanish → English recording.
    func w(_ t: String, _ a: Double, _ b: Double, _ c: Double) -> SpokenWord { SpokenWord(text: t, start: a, end: b, confidence: c) }
    let en: [SpokenWord] = [w("Hi ", 0, 0.3, 0.35), w("Maria", 0.3, 0.8, 0.9), w(", ", 0.9, 0.9, 0.9), w("I ", 0.9, 1.0, 0.77),
        w("wanted ", 1.0, 1.5, 0.91), w("to ", 1.5, 1.7, 0.93), w("confirm ", 1.7, 2.3, 0.78), w("the ", 2.3, 2.5, 0.69),
        w("meeting ", 2.5, 2.8, 0.59), w("for ", 2.8, 3.0, 0.51), w("Thursday ", 3.0, 3.6, 0.83), w("at ", 3.6, 3.7, 0.84),
        w("three ", 3.7, 4.2, 0.65), w("this ", 4.5, 5.4, 0.12), w("week ", 5.4, 5.6, 0.08), w("with ", 5.6, 5.9, 0.06),
        w("the ", 5.9, 6.2, 0.15), w("project", 6.2, 8.0, 0.02), w(". ", 8.6, 8.6, 0.02), w("Thanks", 8.6, 9.1, 0.64),
        w(". ", 9.2, 9.2, 0.64), w("Talk ", 9.2, 9.6, 0.67), w("soon", 9.6, 10.1, 0.68), w(".", 10.5, 10.5, 0.68)]
    let es: [SpokenWord] = [w("Hi ", 0, 0.3, 0.23), w("Maria", 0.3, 0.8, 0.91), w(", ", 0.9, 0.9, 0.91), w("I ", 0.9, 1.0, 0.61),
        w("wanted ", 1.0, 1.5, 0.76), w("to ", 1.5, 1.6, 0.88), w("confirm ", 1.6, 2.3, 0.63), w("the ", 2.3, 2.5, 0.79),
        w("meeting ", 2.5, 2.9, 0.61), w("or ", 2.9, 3.0, 0.78), w("Thursday ", 3.0, 3.7, 0.83), w("at ", 3.7, 3.8, 0.78),
        w("three", 3.8, 4.2, 0.85), w(". ", 4.7, 4.7, 0.85), w("Please ", 4.7, 4.9, 0.16), w("necesito ", 4.9, 5.4, 0.66),
        w("que ", 5.4, 5.5, 0.85), w("me ", 5.5, 5.7, 0.82), w("envíes ", 5.7, 6.1, 0.8), w("el ", 6.1, 6.2, 0.93),
        w("presupuesto ", 6.2, 6.8, 0.93), w("del ", 6.8, 6.9, 0.89), w("proyecto ", 6.9, 7.5, 0.94), w("por ", 7.5, 7.7, 0.94),
        w("favor", 7.7, 8.1, 0.89), w(". ", 8.7, 8.7, 0.89), w("Thanks ", 8.7, 9.1, 0.46), w("Talk ", 9.3, 9.6, 0.46),
        w("soon", 9.6, 10.1, 0.53), w(".", 10.5, 10.5, 0.53)]
    let mixed = LanguageMix.merge(["en_US": en, "es_MX": es], languages: ["en_US", "es_MX"])
    check("mix: 3 pieces en/es/en", mixed.map(\.language) == ["en_US", "es_MX", "en_US"])
    let mixedText = LanguageMix.join(mixed.map(\.text))
    check("mix: English kept", mixedText.hasPrefix("Hi Maria, I wanted to confirm the meeting for Thursday at three"))
    check("mix: Spanish kept", mixedText.contains("necesito que me envíes el presupuesto del proyecto por favor"))
    check("mix: ends in English", mixedText.hasSuffix("Thanks. Talk soon.") || { print("   got:", mixedText); return false }())
    check("mix: single language unchanged", LanguageMix.text(["en_US": en], languages: ["en_US"]).hasPrefix("Hi Maria"))
    check("reads as Spanish", LanguageMix.readsAs("necesito que me envíes el presupuesto del proyecto", language: "es_MX") > 0.5)
    check("reads as English", LanguageMix.readsAs("I wanted to confirm the meeting for Thursday", language: "es_MX") < 0.3)
    check("join adds sentence break", LanguageMix.join(["hello there", "Gracias"]) == "hello there. Gracias")
    // Live merging (Note Taker): phrases come out once both languages are done with them.
    let live = LanguageMix.Stream(languages: ["en_US", "es_MX"])
    live.add("en_US", Array(en.prefix(13)), through: 4.3)
    check("stream waits for all languages", live.drain().isEmpty)
    live.add("es_MX", Array(es.prefix(13)), through: 4.3)
    live.add("en_US", Array(en.dropFirst(13)), through: 10.5)
    live.add("es_MX", Array(es.dropFirst(13)), through: 10.5)
    let streamed = live.drain(final: true)
    check("stream final en/es/en", streamed.map(\.language) == ["en_US", "es_MX", "en_US"])

    // Learning from corrections
    let subs = LearnCore.substitutions(from: "Please send it to Mark at Acme by Friday", to: "Please send it to Marc at ACME by Friday")
    check("learns name fix", subs.contains { $0.0 == "Mark" && $0.1 == "Marc" })
    check("learns casing fix", subs.contains { $0.0 == "Acme" && $0.1 == "ACME" })
    check("ignores big rewrites", LearnCore.substitutions(from: "can you send me the report", to: "Kindly forward the quarterly summary document to me at your earliest convenience").isEmpty)
    var learning = Learning()
    LearnCore.learn(&learning, original: "Talk to Mark tomorrow", edited: "Talk to Marc tomorrow")
    check("one correction isn't automatic yet", LearnCore.learnedFixes(learning).isEmpty)
    LearnCore.learn(&learning, original: "Mark said yes", edited: "Marc said yes")
    check("two corrections become automatic", LearnCore.learnedFixes(learning).contains { $0.heard == "mark" && $0.write == "Marc" })
    check("name learned as a term", LearnCore.learnedTerms(learning).contains("Marc"))
    for _ in 0..<8 { learning.languageCounts["en_US", default: 0] += 1 }
    learning.languageCounts["es_MX"] = 2
    check("language prior", abs((LearnCore.languagePrior(learning)["en_US"] ?? 0) - 0.8) < 0.001)
    LearnCore.remember(&learning, example: "Hi team, the launch moves to Monday. Thanks!", category: "work")
    check("style example kept", LearnCore.styleBlock(learning, category: "work")?.contains("launch moves") == true)

    // CollectivIQ sending rule
    check("route: Notetaker found", CiqRoute.Route.parse("route:notetaker:Notetaker DDR") == .notetaker("Notetaker DDR"))
    check("route: no Notetaker means missing, never another DDR or chat", CiqRoute.Route.parse("route:missing") == .missing
          && CiqRoute.Route.parse("route:assistant:Ana") == nil && CiqRoute.Route.parse("route:none") == nil)
    check("route: wait ignored", CiqRoute.Route.parse("wait") == nil)
    check("route: empty DDR setting means Notetaker", CiqRoute.notetakerName("  ") == "Notetaker" && CiqRoute.notetakerName(" Ana ") == "Ana")
    check("Delivery: missing Notetaker explains why and how to fix", CIQFailure.noNotetaker.fix.contains("Notetaker") && CIQFailure.noNotetaker.retryAfter > 0)
    check("chat models", CiqRoute.chatModels == ["Gemini", "Nemotron"])

    let vtt = MeetingTranscript.parse("WEBVTT\n\n00:00:01.000 --> 00:00:03.000\n<v María Rossi>Hello &amp; welcome.</v>\n\n00:00:04.000 --> 00:00:05.000\n<v Stefano>Thank you.</v>")
    check("VTT names", vtt.count == 2 && vtt[0].speaker == "María Rossi" && vtt[1].speaker == "Stefano")
    check("VTT entities", vtt.first?.text == "Hello & welcome.")
    check("SRT speaker", MeetingTranscript.parse("1\n00:00:01,000 --> 00:00:02,000\nAna: Hola.").first?.speaker == "Ana")
    check("anonymous stays anonymous", MeetingTranscript.parse("Unattributed speech.").first?.speaker == "Speaker")
    var captionRows: [MeetingCaption] = [], captionSession: String?
    let caption = MeetingCaption(service: "meet", session: "first", segment: "1", speaker: "Ana", text: "Hello", received: 1)
    let revised = MeetingCaption(service: "meet", session: "first", segment: "1", speaker: "Ana", text: "Hello everyone.", received: 2)
    let other = MeetingCaption(service: "meet", session: "second", segment: "1", speaker: "Other", text: "Wrong meeting", received: 3)
    MeetingTranscript.merge([caption, revised, other], into: &captionRows, session: &captionSession)
    check("caption revisions deduplicated", captionRows.count == 1 && captionRows[0].text == "Hello everyone.")
    check("caption sessions isolated", captionSession == "first" && captionRows[0].speaker == "Ana")
    check("platform source labelled", MeetingTranscript.combined(local: "Me: local", captions: captionRows).contains("LOCAL AUDIO BACKUP"))
    check("captions off by default", !Prefs().captureMeetingCaptions)
    check("auto installs on by default", Prefs().installUpdatesAutomatically)

    let scribeCases: [(String, String, String)] = [
        ("Hi Stefano,\n\nThe report is ready.\n\nBest regards,\nLaura", "say the report is ready", "The report is ready."),
        ("Stefano: The report is ready.", "say the report is ready", "The report is ready."),
        ("Laura,\n\nPlease send the file by 5.", "tell Laura to send the file by 5", "Please send the file by 5."),
        ("The report is ready.\n\nStefano", "say the report is ready", "The report is ready."),
        ("Hola Stefano,\nEl informe está listo.\n\nSaludos cordiales,\nLaura", "el informe está listo", "El informe está listo."),
        ("Gentile Laura,\nIl rapporto è pronto.\n\nCordiali saluti,\nStefano", "il rapporto è pronto", "Il rapporto è pronto."),
        ("Olá Laura,\nO relatório está pronto.\n\nAtenciosamente,\nStefano", "o relatório está pronto", "O relatório está pronto."),
        ("Hi Laura,\nPlease send the report.", "Hi Laura, please send the report", "Hi Laura,\nPlease send the report."),
        ("Laura will send the report to Stefano.", "Laura will send the report to Stefano", "Laura will send the report to Stefano."),
        ("We need 48,000 euros by Friday.\n\nKind regards,\nStefano", "we need 48,000 euros by Friday", "We need 48,000 euros by Friday."),
        ("Hi Laura\nThe report is ready.", "tell Laura the report is ready", "The report is ready."),
        ("Hello means hola.", "Hello means hola", "Hello means hola."),
        ("Stefano, please send the report.", "please send the report", "please send the report."),
        ("María: El informe está listo.", "el informe está listo", "El informe está listo."),
        ("Paolo — Il rapporto è pronto.", "il rapporto è pronto", "Il rapporto è pronto."),
        ("Hello Stefano,\nStefano: The report is ready.", "the report is ready", "The report is ready."),
        ("Summary: The report is ready.", "summarize the report status", "Summary: The report is ready."),
        ("Laura: The report is ready.", "Laura: The report is ready", "Laura: The report is ready."),
        ("Stefano will send the report.", "Stefano will send the report", "Stefano will send the report."),
        ("I cannot approve the 48,000 euro budget before Friday.", "I cannot approve the 48,000 euro budget before Friday", "I cannot approve the 48,000 euro budget before Friday."),
        ("Stefano The report is ready.", "the report is ready", "The report is ready."),
        ("Stefano I cannot approve the budget.", "I cannot approve the budget", "I cannot approve the budget.")
    ]
    for (output, said, expected) in scribeCases {
        check("Scribe body: \(said)", ScribeRules.bodyOnly(output, dictated: said, context: "Mail: Laura Bianchi to Stefano Roman Gunness"), expected)
    }
    check("Fresh preferences use Right Command", Prefs().hotkey == .rightCommand)
    check("Missing key preferences use Right Command", (try! JSONDecoder().decode(Prefs.self, from: Data("{}".utf8))).hotkey == .rightCommand)
    check("Fresh install defaults to English and Spanish", Prefs().spokenLanguages == ["en_US", "es_US"])
    let freshLanguages = try! JSONDecoder().decode(Prefs.self, from: Data("{}".utf8))
    check("Missing languages default to English and Spanish", freshLanguages.spokenLanguages == ["en_US", "es_US"])
    let singleLanguage = try! JSONDecoder().decode(Prefs.self, from: Data(#"{"localeID":"en_US","languages":[]}"#.utf8))
    check("Explicit single-language choice is preserved", singleLanguage.spokenLanguages == ["en_US"])
    var customLanguages = try! JSONDecoder().decode(Prefs.self, from: Data(#"{"localeID":"it_IT","languages":["pt_BR"]}"#.utf8))
    check("Explicit language pair is preserved", customLanguages.spokenLanguages == ["it_IT", "pt_BR"])
    customLanguages.restoreEnglishSpanish()
    check("Restore bilingual defaults", customLanguages.spokenLanguages == ["en_US", "es_US"])
    check("AI cleanup rejects changed amounts", !TextBrain.keepsMeaning("Please send the budget of 8000 euros by Friday.", "Please send the budget of 48000 euros by Friday."))
    // Faithful dictation: polish what was said, never add to it.
    check("Faithful: clean polish accepted", TextBrain.faithful("I think we should meet on Wednesday at 3 PM.", "um I think we should uh meet on Tuesday no wait Wednesday at 3pm"))
    check("Faithful: reordered grammar fix accepted", TextBrain.faithful("The main contact information includes first name, last name, email and phone number.", "the main point of contact information first name last name email phone number"))
    check("Faithful: Spanish polish accepted", TextBrain.faithful("Cuando hice la compra, no me di cuenta de que era una suscripción.", "cuando hice la compra no me percaté de que era una suscripción"))
    check("Faithful: invented question rejected", !TextBrain.faithful("Should I provide an opinion on this?", "Opinion on this"))
    check("Faithful: invented sentences rejected", !TextBrain.faithful("I need to clarify the video content. I want a bullet point that specifies the focus, ensuring the team knows the plan.", "be able to give me a bullet point exactly what type of video do you want"))
    check("Faithful: invented explanation rejected", ScribeRules.addsContent("They understood the interview, including core values, which demonstrated crucial knowledge.", said: "they understood the interview core values"))
    check("Faithful: answer instead of text rejected", !TextBrain.faithful("Yes, you can unplug it as long as the screen is off and the light is not blinking.", "can I just unplug it"))
    check("Faithful: translation to another language rejected", ScribeRules.addsContent("Quando ho fatto l'acquisto, non mi sono accorto che era un abbonamento.", said: "cuando hice la compra no me percaté de que era una suscripción"))
    check("Faithful: unspoken name from the screen rejected", ScribeRules.addsContent("Every single email related to Stefano", said: "every single email related to"))
    check("Faithful: spoken name kept", !ScribeRules.addsContent("Laura will send the report on Friday.", said: "laura will send the report on friday"))
    check("Faithful: added detail rejected", !TextBrain.faithful("Every single email related to Chase must go to the Finance folder.", "every single email related to"))
    check("Faithful: enhanced writing may connect sentences", TextBrain.faithful("The report is ready, but we need two more days because Legal hasn't approved the contract. Could you confirm whether Friday works?", "the report is ready but we need two more days because legal has not approved the contract ask whether Friday works", strict: false))
    check("Faithful: enhanced writing still can't pad", !TextBrain.faithful("I hope you're doing well. The report is ready. Our team has worked hard on the analysis, the charts and the executive summary, and we are confident it addresses every concern raised during the quarterly review.", "the report is ready", strict: false))
    check("Faithful: enhanced writing may drop instruction words and corrections", TextBrain.faithful("I think we should meet on Wednesday at 3 PM.", "tell Laura um so I think we should uh meet on Tuesday no wait Wednesday at 3pm", strict: false))
    check("Faithful: enhanced writing never translates on its own", !TextBrain.faithful("The report is ready, but we need two more days because the contract approval is missing.", "dile a Laura que el informe está listo pero necesitamos dos días más porque falta la aprobación del contrato", strict: false))
    check("Instruction words: English", ScribeRules.stripInstruction("tell Laura the report is ready") == "The report is ready" && ScribeRules.stripInstruction("let the team know that the launch moves to Monday") == "The launch moves to Monday")
    check("Instruction words: Spanish", ScribeRules.stripInstruction("dile a Laura que el informe está listo") == "El informe está listo")
    check("Instruction words: Portuguese and Italian", ScribeRules.stripInstruction("avisa a Paulo que o relatório está pronto") == "O relatório está pronto" && ScribeRules.stripInstruction("dì a Marco che il rapporto è pronto") == "Il rapporto è pronto")
    check("Instruction words: real content is left alone", ScribeRules.stripInstruction("Laura will tell the team tomorrow") == "Laura will tell the team tomorrow" && ScribeRules.stripInstruction("tell me") == "tell me" && ScribeRules.stripInstruction("I told Laura that we agree") == "I told Laura that we agree")
    check("Rewrite: grammar and formal add nothing; longer and summary may", !RewriteStyle.grammar.mayAdd && !RewriteStyle.formal.mayAdd && RewriteStyle.longer.mayAdd && RewriteStyle.summarize.mayAdd)
    check("Explicit Option preference is not silently reset", (try! JSONDecoder().decode(Prefs.self, from: Data(#"{"hotkey":"rightOption"}"#.utf8))).hotkey == .rightOption)

    for palette in AppPalette.allCases {
        var p = Prefs(); p.palette = palette; p.appearance = .dark
        let decoded = try! JSONDecoder().decode(Prefs.self, from: JSONEncoder().encode(p))
        check("theme round trip \(palette.rawValue)", decoded.palette == palette && decoded.appearance == .dark)
    }
    func luminance(_ color: Color, appearance: NSAppearance) -> Double {
        var components: [Double] = []
        appearance.performAsCurrentDrawingAppearance {
            let rgb = NSColor(color).usingColorSpace(.sRGB)!
            components = [rgb.redComponent, rgb.greenComponent, rgb.blueComponent].map {
                let v = Double($0); return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
        }
        return zip(components, [0.2126, 0.7152, 0.0722]).map(*).reduce(0, +)
    }
    // Every look (standard and SR Mode), in light and dark.
    for (name, theme) in [("standard", BrandStyle.standard), ("SR Mode", BrandStyle.sr)] {
    BrandStyle.theme = theme
    for mode in [NSAppearance.Name.aqua, .darkAqua] {
        let appearance = NSAppearance(named: mode)!
        for foreground in [BrandStyle.ink, BrandStyle.muted, BrandStyle.green, BrandStyle.cyan] + AppPalette.allCases.map(\.ink) {
            for background in [BrandStyle.surface, BrandStyle.canvas, BrandStyle.editor] {
                let a = luminance(foreground, appearance: appearance), b = luminance(background, appearance: appearance)
                check("\(name) readable text \(mode.rawValue)", (max(a, b) + 0.05) / (min(a, b) + 0.05) >= 4.5)
            }
        }
        let fill = luminance(BrandStyle.greenFill, appearance: appearance)
        check("\(name): white text readable on the main button \(mode.rawValue)", 1.05 / (fill + 0.05) >= 4.5)
        let accent = luminance(BrandStyle.green, appearance: appearance), wash = luminance(BrandStyle.greenWash, appearance: appearance)
        check("\(name): the selected page is readable on its highlight \(mode.rawValue)", (max(accent, wash) + 0.05) / (min(accent, wash) + 0.05) >= 4.5)
    }
    }
    BrandStyle.theme = BrandStyle.standard
    check("Four looks plus System", AppAppearance.allCases.map(\.label) == ["System", "Light", "Dark", "SR Mode Light", "SR Mode Dark"])
    check("SR Mode uses its own colors, in light and in dark", AppAppearance.srLight.isSR && AppAppearance.srDark.isSR && !AppAppearance.light.isSR
          && AppAppearance.srLight.scheme == .light && AppAppearance.srDark.scheme == .dark)
    check("SR Mode survives save and load", (try! JSONDecoder().decode(Prefs.self, from: Data(#"{"appearance":"srDark","look":2}"#.utf8))).appearance == .srDark)
    let badTheme = try! JSONDecoder().decode(Prefs.self, from: Data(#"{"palette":"invalid","appearance":"invalid"}"#.utf8))
    check("unknown theme falls back safely", badTheme.palette == .forest && badTheme.appearance == .light)
    let oldLook = try! JSONDecoder().decode(Prefs.self, from: Data(#"{"palette":"ocean","appearance":"dark"}"#.utf8))
    check("settings from before 3.0.6 move to the light green look once", oldLook.palette == .forest && oldLook.appearance == .light && oldLook.look == 2)
    let chosen = try! JSONDecoder().decode(Prefs.self, from: Data(#"{"palette":"ocean","appearance":"dark","look":2}"#.utf8))
    check("a choice made in the new look is kept", chosen.palette == .ocean && chosen.appearance == .dark)

    // Exercise the actual AppKit hotkey handler with physical modifier bits and controlled time.
    func flags(_ code: UInt16, _ bits: UInt) -> NSEvent {
        NSEvent.keyEvent(with: .flagsChanged, location: .zero, modifierFlags: NSEvent.ModifierFlags(rawValue: bits),
                         timestamp: 0, windowNumber: 0, context: nil, characters: "", charactersIgnoringModifiers: "",
                         isARepeat: false, keyCode: code)!
    }
    let command: UInt = NSEvent.ModifierFlags.command.rawValue, shift: UInt = NSEvent.ModifierFlags.shift.rawValue
    let key = Hotkeys(); key.hotkey = .rightCommand
    var starts: [(Bool, Bool)] = [], stops = 0, cancels = 0, promotions = 0
    key.onStart = { starts.append(($0, $1)) }; key.onStop = { stops += 1 }
    key.onCancel = { cancels += 1 }; key.onScribe = { promotions += 1 }
    let t = Date(timeIntervalSince1970: 1000)
    _ = key.handle(flags(54, command | 0x10), now: t)
    _ = key.handle(flags(54, 0), now: t.addingTimeInterval(1))
    check("Right Command starts/stops ordinary dictation", starts.count == 1 && !starts[0].0 && stops == 1)
    _ = key.handle(flags(56, shift | 0x02), now: t.addingTimeInterval(2))
    _ = key.handle(flags(54, command | 0x10 | shift | 0x02), now: t.addingTimeInterval(2.1))
    _ = key.handle(flags(54, shift | 0x02), now: t.addingTimeInterval(3))
    check("Shift then Command starts Scribe", starts.count == 2 && starts[1].0 && stops == 2)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(4))
    _ = key.handle(flags(56, command | 0x10 | shift | 0x02), now: t.addingTimeInterval(4.1))
    _ = key.handle(flags(54, shift | 0x02), now: t.addingTimeInterval(5))
    check("Command then Shift promotes to Scribe", promotions == 1 && stops == 3)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(6))
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(6.9))
    _ = key.handle(flags(54, 0), now: t.addingTimeInterval(7))
    check("Repeated modifier event does not reset hold duration", stops == 4 && cancels == 0)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(8))
    _ = key.handle(flags(54, command | 0x08), now: t.addingTimeInterval(9))
    check("Releasing right Command while left Command is held ends recording", stops == 5 && !key.recording)
    let beforeLeft = starts.count
    _ = key.handle(flags(55, command | 0x08), now: t.addingTimeInterval(10))
    check("Left Command remains an ordinary shortcut key", starts.count == beforeLeft)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(11))
    _ = key.handle(flags(54, 0), now: t.addingTimeInterval(11.1))
    check("Quick tap is cancelled", cancels == 1 && !key.recording)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(11.2))
    check("Double tap starts hands free", starts.last?.1 == true)
    _ = key.handle(flags(54, 0), now: t.addingTimeInterval(11.3))
    check("Hands free survives release", key.recording)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(12))
    _ = key.handle(flags(54, 0), now: t.addingTimeInterval(12.1))
    check("Next tap stops hands free", stops == 6 && !key.recording)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(13))
    key.hotkey = .rightOption
    check("Changing hotkey cancels old key state", cancels == 2 && !key.recording)
    _ = key.handle(flags(61, NSEvent.ModifierFlags.option.rawValue | 0x40), now: t.addingTimeInterval(14))
    _ = key.handle(flags(61, 0), now: t.addingTimeInterval(15))
    check("Option selection still works", stops == 7)
    key.hotkey = .rightCommand
    var noteToggles = 0
    key.onTripleShift = { noteToggles += 1 }
    for i in 0..<3 {
        let time = t.addingTimeInterval(20 + Double(i) * 0.2)
        _ = key.handle(flags(60, shift | 0x04), now: time)
        _ = key.handle(flags(60, 0), now: time.addingTimeInterval(0.08))
    }
    check("Right Shift triple tap still starts notes", noteToggles == 1)
    _ = key.handle(flags(54, command | 0x10), now: t.addingTimeInterval(22))
    _ = key.handle(flags(60, command | 0x10 | shift | 0x04), now: t.addingTimeInterval(22.1))
    _ = key.handle(flags(54, shift | 0x04), now: t.addingTimeInterval(23))
    _ = key.handle(flags(60, 0), now: t.addingTimeInterval(23.1))
    check("Right Shift plus Command enhances without toggling notes", promotions == 2 && noteToggles == 1)

    var setup = SpeechSetupState()
    let englishSpanish = ["en_US", "es_US"], italian = ["it_IT"]
    check("Speech setup begins once", setup.begin(englishSpanish) && setup.isPreparing)
    check("Repeated preparation cannot overlap", !setup.begin(italian))
    check("Old preparation cannot mark changed languages ready", !setup.complete(englishSpanish, current: italian, succeeded: true) && !setup.isReady(for: italian) && !setup.isPreparing)
    check("New selection can prepare after old result", setup.begin(italian))
    check("Failed setup is retryable, never ready", setup.complete(italian, current: italian, succeeded: false) && !setup.isReady(for: italian) && setup.phase == .failed)
    check("Setup retry begins", setup.begin(italian))
    check("Successful setup is ready for exact languages", setup.complete(italian, current: italian, succeeded: true) && setup.isReady(for: italian) && !setup.isReady(for: englishSpanish))
    check("Unrelated late setup result is ignored", !setup.complete(englishSpanish, current: englishSpanish, succeeded: true) && setup.isReady(for: italian))

    let toolCases: [(WritingAction, String, String)] = [
        (.whitespace, "  Hola   María  \n\tbudget  48,000  ", "Hola María\nbudget 48,000"),
        (.quotes, "“Olá” and ‘ciao’", "\"Olá\" and 'ciao'"),
        (.joinLines, " First \n\nSecond  ", "First Second"),
        (.bullets, "1. First\n- Second", "- First\n- Second"),
        (.numbered, "• Uno\n\n- [x] Dos", "1. Uno\n2. Dos"),
        (.checklist, "- First\n2. Second", "- [ ] First\n- [ ] Second"),
        (.deduplicate, "Yes\nYes\nNo\nYes", "Yes\nNo\nYes"),
        (.timestamps, "[01:23] María: Hola\n00:02:04.500 Stefano: Hello", "María: Hola\nStefano: Hello"),
        (.timestamps, "The time is 01:23 and the amount is 48,000", "The time is 01:23 and the amount is 48,000")
    ]
    for (action, input, expected) in toolCases { check("Writing tool \(action.label)", WritingTools.apply(action, to: input), expected) }
    check("Literal find with punctuation", WritingTools.occurrences("$1", in: "$1 and $1", caseSensitive: false) == 2)
    check("Find case sensitivity", WritingTools.occurrences("hola", in: "Hola hola", caseSensitive: true) == 1)
    check("Replace is literal, not regex template", WritingTools.replacing("$1", with: "$2", in: "$1 budget", caseSensitive: false), "$2 budget")
    check("Empty find changes nothing", WritingTools.replacing("", with: "x", in: "Hola", caseSensitive: false), "Hola")
    check("Reading defaults", Prefs().readingSize == 17 && Prefs().noteSort == .newest)
    check("Invalid reading size falls back", (try! JSONDecoder().decode(Prefs.self, from: Data(#"{"readingSize":999}"#.utf8))).readingSize == 17)

    print(failures == 0 ? "✓ All \(passed) Mac rule tests passed" : "\(failures) failed, \(passed) passed")
    exit(failures == 0 ? 0 : 1)
}

MainActor.assumeIsolated { run() }
