import SwiftUI
import UIKit

// MARK: - Colors
struct AppColors {
    // Core backgrounds
    static let background = Color(hex: "#050505")
    static let surface = Color(hex: "#121212")
    static let surfaceHighlight = Color(hex: "#1E1E1E")
    static let surfaceBorder = Color(hex: "#2A2A2A")
    
    // Gold accent — the app's primary brand color
    static let gold = Color(hex: "#D4AF37")
    static let goldLight = Color(hex: "#F4C430")
    static let goldDark = Color(hex: "#AA8C2C")
    
    // Text
    static let textPrimary = Color(hex: "#F5F5F0")
    static let textSecondary = Color(hex: "#A1A1AA")
    static let textTertiary = Color(hex: "#52525B")
    
    static let success = Color(hex: "#10B981")
    static let error = Color(hex: "#EF4444")
    static let warning = Color(hex: "#F59E0B")
    
    // Fasting type colors
    static let ekadashi = Color(hex: "#A78BFA")
    static let purnima = Color(hex: "#FBBF24")
    static let amavasya = Color(hex: "#6366F1")
    static let pradosh = Color(hex: "#14B8A6")
    static let somvar = Color(hex: "#F472B6")
    static let satyanarayan = Color(hex: "#FB923C")
    
    // Deity badge colors
    static let vishnu = Color(hex: "#A78BFA")
    static let shiva = Color(hex: "#14B8A6")
    static let ganesha = Color(hex: "#FB923C")
    static let chandraDeva = Color(hex: "#E8E8E8")
}

// MARK: - Spacing
struct AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
    static let huge: CGFloat = 40
}

// MARK: - Font Sizes
struct AppFontSize {
    static let xs: CGFloat = 12
    static let sm: CGFloat = 14
    static let base: CGFloat = 16
    static let lg: CGFloat = 18
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 30
    static let huge: CGFloat = 36
    static let mega: CGFloat = 48
}

// MARK: - Border Radius
struct AppRadius {
    static let sm: CGFloat = 4
    static let md: CGFloat = 8
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let full: CGFloat = 9999
}

// MARK: - Glass Helpers

/// Preferred font weight for text rendered on glass surfaces.
/// SF Pro Display medium provides good legibility against translucent backgrounds.
extension Font {
    static func glassTitle(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }
    static func glassCaption(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }
    
    /// New York serif heading — spiritual/premium feel.
    static func serifHeading(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

// MARK: - Soft Shadow
extension View {
    /// Subtle elevation shadow for cards — premium wellness aesthetic.
    func softShadow() -> some View {
        self.shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Haptic Feedback
enum HapticFeedback {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

// MARK: - Shimmer Border
/// A 1pt gradient stroke that adapts to light/dark mode.
struct ShimmerBorder: ViewModifier {
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var scheme
    
    private var opacity: Double { scheme == .dark ? 0.15 : 0.10 }
    
    func body(content: Content) -> some View {
        content.overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(opacity * 1.5),
                            Color.white.opacity(opacity * 0.3),
                            Color.white.opacity(opacity),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

extension View {
    func shimmerBorder(cornerRadius: CGFloat = AppRadius.lg) -> some View {
        modifier(ShimmerBorder(cornerRadius: cornerRadius))
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
