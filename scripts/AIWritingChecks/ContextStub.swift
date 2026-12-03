// Synthetic context only. No screen or user data is read by this check.
import Foundation

struct CaptureContext {
    var appName = "Mail"
    var category: AppCategory = .email
    var screenText: String? = "From: Laura Bianchi. To: Stefano Roman Gunness. Subject: Budget review. Dear Stefano, please confirm the numbers. Kind regards, Laura."
    var windowTitle: String? = "Budget review — Stefano Roman Gunness"
    func promptBlock(maxScreen: Int = 1200) -> String { "App: Mail\n" + (screenText ?? "") }
    func spellingBlock() -> String { "App: Mail\nNames and terms on screen (spelling reference only; never add them): Laura, Bianchi, Stefano" }
}
