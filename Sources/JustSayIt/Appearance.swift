// Just Say It – Stefano Roman Gunness · MIT License
import SwiftUI
import AppKit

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
        content.tint(store.prefs.palette.color).preferredColorScheme(store.prefs.appearance.scheme)
    }
}

struct AppearanceSettings: View {
    @ObservedObject var store: Store
    var body: some View {
        Section("Appearance") {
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
                    Text("Applied immediately. Recording-status colors stay unchanged.").font(.caption).foregroundStyle(.secondary)
                }
            }.padding(.vertical, 6)
        }
    }
}
