import SwiftUI

/// Shared color tokens for the Liquid Glass surfaces.
public enum LiquidGlassTheme {
    /// Deep ink canvas, useful behind translucent cards.
    public static let background = Color(liquidGlassHex: 0x0A0B0F)
    /// Card surface.
    public static let card = Color(liquidGlassHex: 0x14161D)
    /// Electric lime accent used by the selection pill.
    public static let accent = Color(liquidGlassHex: 0xC8FF3D)
    /// Muted label color for unselected tabs.
    public static let secondaryText = Color(liquidGlassHex: 0x9AA0B4)
    /// Default card corner radius.
    public static let cardRadius: CGFloat = 22
}

extension Color {
    init(liquidGlassHex hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// Specular border: light catches the top-leading corner and fades toward the bottom.
struct GlassStroke: View {
    var radius: CGFloat
    var tint: Color? = nil
    var capsule: Bool = false

    private var gradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(0.32),
                (tint ?? Color.white).opacity(0.14),
                Color.white.opacity(0.06),
                Color.white.opacity(0.12),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        if capsule {
            Capsule(style: .continuous).strokeBorder(gradient, lineWidth: 1)
        } else {
            RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(gradient, lineWidth: 1)
        }
    }
}

/// Frosted Liquid Glass surface: a blurred material, a light sheen, and a luminous border.
struct GlassSurface: View {
    var radius: CGFloat = LiquidGlassTheme.cardRadius
    var tint: Color? = nil
    var capsule: Bool = false
    /// regularMaterial for floating chrome such as the tab bar; ultraThinMaterial for cards.
    var prominent: Bool = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: capsule ? 999 : radius, style: .continuous)
        ZStack {
            if prominent {
                shape.fill(.regularMaterial)
            } else {
                shape.fill(.ultraThinMaterial)
            }
            shape.fill(LiquidGlassTheme.background.opacity(prominent ? 0.22 : 0.14))
            shape.fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.14),
                        Color.white.opacity(0.05),
                        Color.white.opacity(0.02),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            if let tint {
                shape.fill(
                    LinearGradient(
                        colors: [tint.opacity(0.16), tint.opacity(0.02)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
            shape
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.22), Color.white.opacity(0)],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 1
                )
                .padding(1)
        }
        .overlay(GlassStroke(radius: radius, tint: tint, capsule: capsule))
        .clipShape(shape)
    }
}

/// Pads content and places it on a lightweight glassmorphic card.
public struct GlassCardModifier: ViewModifier {
    var padding: CGFloat
    var radius: CGFloat
    var tint: Color?

    public init(
        padding: CGFloat = 16,
        radius: CGFloat = LiquidGlassTheme.cardRadius,
        tint: Color? = nil
    ) {
        self.padding = padding
        self.radius = radius
        self.tint = tint
    }

    public func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(GlassSurface(radius: radius, tint: tint))
            .shadow(color: Color.black.opacity(0.22), radius: 8, x: 0, y: 4)
    }
}

public extension View {
    /// Wraps the view in a translucent glass card with a thin specular border.
    func glassCard(
        padding: CGFloat = 16,
        radius: CGFloat = LiquidGlassTheme.cardRadius,
        tint: Color? = nil
    ) -> some View {
        modifier(GlassCardModifier(padding: padding, radius: radius, tint: tint))
    }
}
