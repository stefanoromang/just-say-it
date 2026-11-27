// Just Say It – Stefano Roman Gunness · MIT License
import SwiftUI
import AppKit

/// Midnight enamel, brushed silver and the microphone's pink/cyan light.
enum BrandStyle {
    static func adaptive(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let hex = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: Double((hex >> 16) & 255) / 255,
                           green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, alpha: 1)
        })
    }
    static let canvas = adaptive(0xEEF2F9, 0x101626)
    static let surface = adaptive(0xFFFFFF, 0x1B263B)
    static let editor = adaptive(0xF8FAFE, 0x121D30)
    static let border = adaptive(0x79869C, 0x65748F)
    static let ink = adaptive(0x202D44, 0xEDF2FA)
    static let muted = adaptive(0x526078, 0xB9C5D8)
    static let cyan = adaptive(0x12667C, 0x74D9F1)
    static let pink = adaptive(0x9A315F, 0xF3A2CC)
    static var spectrum: LinearGradient {
        LinearGradient(colors: [pink, adaptive(0x6E52D4, 0xB7A7FF), cyan], startPoint: .leading, endPoint: .trailing)
    }
}

struct BrandCanvas: View {
    var body: some View {
        LinearGradient(colors: [BrandStyle.surface, BrandStyle.canvas, BrandStyle.canvas], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea().accessibilityHidden(true)
    }
}

struct BrandPanel: ViewModifier {
    @Environment(\.colorSchemeContrast) private var contrast
    var radius: CGFloat = 16
    func body(content: Content) -> some View {
        content.background(BrandStyle.surface, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(BrandStyle.border.opacity(contrast == .increased ? 1 : 0.6), lineWidth: contrast == .increased ? 2 : 1))
    }
}

struct BrandGroupBoxStyle: GroupBoxStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            configuration.label.font(.headline).foregroundStyle(BrandStyle.ink)
            configuration.content.frame(maxWidth: .infinity, alignment: .leading)
        }.padding(18).modifier(BrandPanel())
    }
}

struct BrandMark: View {
    var size: CGFloat = 48
    var body: some View {
        if let url = Bundle.main.resourceURL?.appendingPathComponent("BrandIcon.png"), let image = NSImage(contentsOf: url) {
            Image(nsImage: image).resizable().interpolation(.high).scaledToFit().frame(width: size, height: size).accessibilityLabel("Just Say It notebook and microphone logo")
        } else {
            Image(systemName: "waveform").font(.system(size: size * 0.5)).frame(width: size, height: size).accessibilityLabel("Just Say It")
        }
    }
}

enum AppPalette: String, Codable, CaseIterable, Identifiable {
    case violet, ocean, forest, rose, amber
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var color: Color {
        switch self {
        case .violet: Color(red: 0.43, green: 0.32, blue: 0.83)
        case .ocean: Color(red: 0.08, green: 0.43, blue: 0.76)
        case .forest: Color(red: 0.08, green: 0.48, blue: 0.34)
        case .rose: Color(red: 0.72, green: 0.21, blue: 0.39)
        case .amber: Color(red: 0.59, green: 0.35, blue: 0.06)
        }
    }
    var ink: Color {
        switch self {
        case .violet: BrandStyle.adaptive(0x6E52D4, 0xB7A7FF)
        case .ocean: BrandStyle.adaptive(0x146EC2, 0x86C8FF)
        case .forest: BrandStyle.adaptive(0x147A57, 0x79DFBC)
        case .rose: BrandStyle.adaptive(0xB83664, 0xF2A4C4)
        case .amber: BrandStyle.adaptive(0x965A0F, 0xF2CD8A)
        }
    }
}

enum AppAppearance: String, Codable, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var scheme: ColorScheme? { self == .system ? nil : self == .dark ? .dark : .light }
}

struct AppTheme: ViewModifier {
    @ObservedObject var store = Store.shared
    func body(content: Content) -> some View {
        content
            .foregroundStyle(BrandStyle.ink)
            .tint(store.prefs.palette.ink)
            .buttonStyle(.bordered)
            .groupBoxStyle(BrandGroupBoxStyle())
            .background { BrandCanvas() }
            .preferredColorScheme(store.prefs.appearance.scheme)
    }
}

struct AppearanceSettings: View {
    @ObservedObject var store: Store
    var body: some View {
        Section("Appearance") {
            HStack(spacing: 14) {
                BrandMark(size: 52)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Midnight notebook").font(.headline)
                    Text("Silver edges. Pink and cyan light. Inspired by your app icon.")
                        .font(.caption).foregroundStyle(BrandStyle.muted)
                }
            }.padding(.vertical, 6)
            HStack(spacing: 10) {
                ForEach(AppPalette.allCases) { p in
                    Button { store.prefs.palette = p } label: {
                        ZStack {
                            Circle().fill(p.color).frame(width: 30, height: 30)
                            if store.prefs.palette == p { Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white) }
                        }.padding(4).overlay(Circle().strokeBorder(store.prefs.palette == p ? p.color : .clear, lineWidth: 2))
                    }.buttonStyle(.plain).help(p.label).accessibilityLabel(p.label + " palette")
                        .accessibilityAddTraits(store.prefs.palette == p ? .isSelected : [])
                }
            }.padding(.vertical, 4)
            Picker("Color palette", selection: $store.prefs.palette) {
                ForEach(AppPalette.allCases) { p in Text(p.label).tag(p) }
            }
            Picker("Window appearance", selection: $store.prefs.appearance) {
                ForEach(AppAppearance.allCases) { Text($0.label).tag($0) }
            }.pickerStyle(.segmented)
            HStack {
                RoundedRectangle(cornerRadius: 7).fill(store.prefs.palette.color).frame(width: 34, height: 34)
                VStack(alignment: .leading) {
                    Text("\(store.prefs.palette.label) workspace").font(.headline)
                    Text("Your accent, on the logo-inspired workspace. Status colors stay unchanged.").font(.caption).foregroundStyle(BrandStyle.muted)
                }
            }.padding(.vertical, 6)
        }
    }
}
