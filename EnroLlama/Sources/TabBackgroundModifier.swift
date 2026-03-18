import SwiftUI
import AppKit

// MARK: - Appearance-aware palette

private enum EnroLlamaDynamic {
    static func isDark(_ appearance: NSAppearance) -> Bool {
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
    }

    /// Main window / text field background.
    static func tint(_ appearance: NSAppearance) -> NSColor {
        if isDark(appearance) {
            return NSColor(calibratedRed: 46 / 255, green: 40 / 255, blue: 58 / 255, alpha: 1)
        }
        return NSColor(calibratedRed: 248 / 255, green: 245 / 255, blue: 252 / 255, alpha: 1)
    }

    static func tintHeader(_ appearance: NSAppearance) -> NSColor {
        if isDark(appearance) {
            return NSColor(calibratedRed: 54 / 255, green: 46 / 255, blue: 70 / 255, alpha: 1)
        }
        return NSColor(calibratedRed: 242 / 255, green: 236 / 255, blue: 250 / 255, alpha: 1)
    }

    static func launchGradientTop(_ appearance: NSAppearance) -> NSColor {
        if isDark(appearance) {
            return NSColor(calibratedRed: 58 / 255, green: 48 / 255, blue: 78 / 255, alpha: 1)
        }
        return NSColor(calibratedRed: 224 / 255, green: 207 / 255, blue: 252 / 255, alpha: 1)
    }

    static func launchGradientBottom(_ appearance: NSAppearance) -> NSColor {
        if isDark(appearance) {
            return NSColor(calibratedRed: 34 / 255, green: 28 / 255, blue: 46 / 255, alpha: 1)
        }
        return NSColor(calibratedRed: 169 / 255, green: 131 / 255, blue: 228 / 255, alpha: 1)
    }

    static func launchTitle(_ appearance: NSAppearance) -> NSColor {
        if isDark(appearance) {
            return NSColor(calibratedRed: 228 / 255, green: 218 / 255, blue: 248 / 255, alpha: 1)
        }
        return NSColor(calibratedRed: 76 / 255, green: 43 / 255, blue: 128 / 255, alpha: 1)
    }

    static func launchSubtitle(_ appearance: NSAppearance) -> NSColor {
        if isDark(appearance) {
            return NSColor(calibratedRed: 200 / 255, green: 188 / 255, blue: 228 / 255, alpha: 1)
        }
        return NSColor(calibratedRed: 76 / 255, green: 43 / 255, blue: 128 / 255, alpha: 0.85)
    }
}

// MARK: - Logo Color Scheme

/// Colors derived from the EnroLlama logo (llama + laptop icon).
extension Color {
    /// Main purple — llama body fill (#935FE2).
    static let enrolLlamaPurple = Color(red: 147/255, green: 95/255, blue: 226/255)
    /// Dark accent — outlines and details (#4C2B80).
    static let enrolLlamaDark = Color(red: 76/255, green: 43/255, blue: 128/255)
    /// Light lavender — launch gradient top (light mode); dark purple top in dark mode.
    static var enrolLlamaLight: Color {
        Color(nsColor: NSColor(name: "com.enrolllama.light", dynamicProvider: EnroLlamaDynamic.launchGradientTop))
    }
    /// Mid purple — launch gradient bottom (light mode); deeper purple in dark mode.
    static var enrolLlamaMid: Color {
        Color(nsColor: NSColor(name: "com.enrolllama.mid", dynamicProvider: EnroLlamaDynamic.launchGradientBottom))
    }
    /// Main window / text areas — light lavender (light) / dark purple (dark).
    static var enrolLlamaTint: Color {
        Color(nsColor: NSColor(name: "com.enrolllama.tint", dynamicProvider: EnroLlamaDynamic.tint))
    }
    /// Header bar — slightly stronger than tint in each mode.
    static var enrolLlamaTintHeader: Color {
        Color(nsColor: NSColor(name: "com.enrolllama.tintHeader", dynamicProvider: EnroLlamaDynamic.tintHeader))
    }
    /// Launch screen title text.
    static var enrolLlamaLaunchTitle: Color {
        Color(nsColor: NSColor(name: "com.enrolllama.launchTitle", dynamicProvider: EnroLlamaDynamic.launchTitle))
    }
    /// Launch screen subtitle.
    static var enrolLlamaLaunchSubtitle: Color {
        Color(nsColor: NSColor(name: "com.enrolllama.launchSubtitle", dynamicProvider: EnroLlamaDynamic.launchSubtitle))
    }
}

/// Dynamic tint for AppKit (NSTextField); follows system appearance.
extension NSColor {
    static var enrolLlamaTint: NSColor {
        NSColor(name: "com.enrolllama.fieldTint", dynamicProvider: EnroLlamaDynamic.tint)
    }
}

// MARK: - Tab Background Modifier

/// Adds a decorative circle background with the logo's main color to tab content.
struct TabBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            // Decorative circles — soft accent from logo color
            GeometryReader { geometry in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.enrolLlamaPurple.opacity(0.12),
                                Color.enrolLlamaPurple.opacity(0.04),
                                Color.clear
                            ],
                            center: .topTrailing,
                            startRadius: 0,
                            endRadius: geometry.size.width * 0.8
                        )
                    )
                    .frame(width: geometry.size.width * 1.2, height: geometry.size.width * 1.2)
                    .offset(x: geometry.size.width * 0.3, y: -geometry.size.height * 0.2)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.enrolLlamaPurple.opacity(0.08),
                                Color.enrolLlamaPurple.opacity(0.02),
                                Color.clear
                            ],
                            center: .bottomLeading,
                            startRadius: 0,
                            endRadius: geometry.size.height * 0.6
                        )
                    )
                    .frame(width: geometry.size.height * 1.0, height: geometry.size.height * 1.0)
                    .offset(x: -geometry.size.width * 0.2, y: geometry.size.height * 0.4)
            }
            .allowsHitTesting(false)

            content
        }
    }
}

// MARK: - View Extension

extension View {
    func tabAccentBackground() -> some View {
        modifier(TabBackgroundModifier())
    }
}
