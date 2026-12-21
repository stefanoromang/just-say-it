// Just Say It – Stefano Roman Gunness · MIT License
import SwiftUI
import AppKit

/// A bright, quiet workspace with one green accent; charcoal in dark mode.
enum BrandStyle {
    static func adaptive(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let hex = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: Double((hex >> 16) & 255) / 255,
                           green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, alpha: 1)
        })
    }

    /// One set of colors: light and dark values for each role.
    struct Theme {
        let canvas, surface, editor, border, ink, muted, accent, wash, fill, second: (UInt32, UInt32)
    }
    /// The standard look: near-white canvas, white cards, dark ink and one green accent. Charcoal in dark mode.
    static let standard = Theme(canvas: (0xF6F7F9, 0x12161B), surface: (0xFFFFFF, 0x1C2229), editor: (0xFFFFFF, 0x161B21),
                                border: (0xD5DAE1, 0x3A444F), ink: (0x16202B, 0xEEF1F4), muted: (0x55606E, 0xAEB7C2),
                                accent: (0x0B7A5C, 0x5FD9B4), wash: (0xE3F4EE, 0x1D3A33), fill: (0x0B7A5C, 0x0B7A5C), second: (0x0E6B74, 0x7ACFD9))
    /// SR Mode, Stefano Roman's own colors: neon red as the main color, with Optimus Prime blue in light
    /// and Bumblebee yellow on black in dark.
    static let sr = Theme(canvas: (0xEEF6F9, 0x000000), surface: (0xFFFFFF, 0x0A0B10), editor: (0xFFFFFF, 0x12141C),
                          border: (0xC5D6DE, 0x3A3F52), ink: (0x0A2230, 0xF2F5FF), muted: (0x4A6170, 0xA9B1C6),
                          accent: (0xB8000F, 0xFF5C5C), wash: (0xFDE8EA, 0x2A0A0C), fill: (0xC8000F, 0xD40F18), second: (0x1447E6, 0xFFF200))
    /// Which set is showing. Set from the saved preference; the colors below follow it.
    nonisolated(unsafe) static var theme = standard

    private static func role(_ pick: @escaping (Theme) -> (UInt32, UInt32)) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let pair = pick(theme)
            let hex = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? pair.1 : pair.0
            return NSColor(srgbRed: Double((hex >> 16) & 255) / 255,
                           green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, alpha: 1)
        })
    }
    static let canvas = role { $0.canvas }
    static let surface = role { $0.surface }
    static let editor = role { $0.editor }
    static let border = role { $0.border }
    static let ink = role { $0.ink }
    static let muted = role { $0.muted }
    /// The accent: the selected page, links and highlights. Green in the standard look, red in SR Mode.
    static let green = role { $0.accent }
    /// A soft wash of the accent, behind the selected page and icon tiles.
    static let greenWash = role { $0.wash }
    /// Solid fill for the main button; white text sits on it in every mode.
    static let greenFill = role { $0.fill }
    /// The second color: small labels and details. Teal in the standard look; blue or yellow in SR Mode.
    static let cyan = role { $0.second }
    static let pink = green
    static var spectrum: LinearGradient {
        LinearGradient(colors: [border.opacity(0.6), border.opacity(0.6)], startPoint: .leading, endPoint: .trailing)
    }
}

struct BrandCanvas: View {
    var body: some View {
        BrandStyle.canvas.ignoresSafeArea().accessibilityHidden(true)
    }
}

struct BrandPanel: ViewModifier {
    @Environment(\.colorSchemeContrast) private var contrast
    var radius: CGFloat = 16
    func body(content: Content) -> some View {
        content.background(BrandStyle.surface, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(contrast == .increased ? BrandStyle.muted : BrandStyle.border, lineWidth: 1))
            .shadow(color: .black.opacity(0.05), radius: 10, y: 3)
    }
}

/// The one main action on a screen: solid green with white text, the same in every system setting.
struct MainButtonStyle: ButtonStyle {
    var color: Color = BrandStyle.greenFill
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.body.weight(.semibold)).foregroundStyle(.white)
            .padding(.horizontal, 18).padding(.vertical, 9)
            .background(color.opacity(configuration.isPressed ? 0.82 : 1), in: RoundedRectangle(cornerRadius: 9))
            .opacity(enabled ? 1 : 0.5)
            .contentShape(RoundedRectangle(cornerRadius: 9))
    }
}

struct BrandGroupBoxStyle: GroupBoxStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            configuration.label.font(.headline).foregroundStyle(BrandStyle.ink)
            configuration.content.frame(maxWidth: .infinity, alignment: .leading)
        }.padding(22).modifier(BrandPanel())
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
    var label: String { self == .forest ? "Green" : rawValue.capitalized }
    var color: Color {
        switch self {
        case .violet: Color(red: 0.43, green: 0.32, blue: 0.83)
        case .ocean: Color(red: 0.08, green: 0.43, blue: 0.76)
        case .forest: Color(red: 0.043, green: 0.478, blue: 0.361)
        case .rose: Color(red: 0.72, green: 0.21, blue: 0.39)
        case .amber: Color(red: 0.59, green: 0.35, blue: 0.06)
        }
    }
    var ink: Color {
        switch self {
        case .violet: BrandStyle.adaptive(0x6E52D4, 0xB7A7FF)
        case .ocean: BrandStyle.adaptive(0x146EC2, 0x86C8FF)
        case .forest: BrandStyle.adaptive(0x0B7A5C, 0x5FD9B4)
        case .rose: BrandStyle.adaptive(0xB83664, 0xF2A4C4)
        case .amber: BrandStyle.adaptive(0x965A0F, 0xF2CD8A)
        }
    }
}

enum AppAppearance: String, Codable, CaseIterable, Identifiable {
    case system, light, dark, srLight, srDark
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        case .srLight: "SR Mode Light"
        case .srDark: "SR Mode Dark"
        }
    }
    var scheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light, .srLight: .light
        case .dark, .srDark: .dark
        }
    }
    /// SR Mode uses Stefano Roman's own colors instead of the standard set.
    var isSR: Bool { self == .srLight || self == .srDark }
    var theme: BrandStyle.Theme { isSR ? BrandStyle.sr : BrandStyle.standard }
}

struct AppTheme: ViewModifier {
    @ObservedObject var store = Store.shared
    func body(content: Content) -> some View {
        // The colors read this, so it is set before anything draws; `.id` below redraws when the look changes.
        BrandStyle.theme = store.prefs.appearance.theme
        return content
            .foregroundStyle(BrandStyle.ink)
            .tint(store.prefs.appearance.isSR ? BrandStyle.green : store.prefs.palette.ink)
            .buttonStyle(.bordered)
            .groupBoxStyle(BrandGroupBoxStyle())
            .background { BrandCanvas() }
            .preferredColorScheme(store.prefs.appearance.scheme)
            .id(store.prefs.appearance.isSR)
    }
}

struct AppearanceSettings: View {
    @ObservedObject var store: Store
    var body: some View {
        Section("Appearance") {
            HStack(spacing: 14) {
                BrandMark(size: 52)
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.prefs.appearance.isSR ? "SR Mode" : "Clean and bright").font(.headline)
                    Text(store.prefs.appearance.isSR ? "Stefano Roman's colors: neon red, with blue in light and yellow on black in dark."
                         : "White cards, dark text and one accent color. Dark is one click away.")
                        .font(.caption).foregroundStyle(BrandStyle.muted)
                }
            }.padding(.vertical, 6)
            Picker("Look", selection: $store.prefs.appearance) {
                ForEach(AppAppearance.allCases) { Text($0.label).tag($0) }
            }
            if !store.prefs.appearance.isSR {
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
            Picker("Accent color", selection: $store.prefs.palette) {
                ForEach(AppPalette.allCases) { p in Text(p.label).tag(p) }
            }
            }
        }
    }
}
