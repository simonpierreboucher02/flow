import SwiftUI

// MARK: - Design System

enum DS {
    // Spacing scale (4pt base)
    enum Spacing {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
        static let xxxl: CGFloat = 32
        static let huge: CGFloat = 48
    }

    // Corner radius
    enum Radius {
        static let sm: CGFloat = 4
        static let md: CGFloat = 8
        static let lg: CGFloat = 10
        static let xl: CGFloat = 12
        static let xxl: CGFloat = 16
        static let pill: CGFloat = 20
    }

    // Shadows
    enum Shadow {
        static let color = Color.black.opacity(0.08)
        static let colorMedium = Color.black.opacity(0.12)
        static let colorHeavy = Color.black.opacity(0.18)
        static let radius: CGFloat = 3
        static let radiusMedium: CGFloat = 6
        static let radiusHeavy: CGFloat = 12
        static let y: CGFloat = 1
        static let yMedium: CGFloat = 2
        static let yHeavy: CGFloat = 4
    }

    // Animation
    enum Animation {
        static let quick: SwiftUI.Animation = .easeInOut(duration: 0.15)
        static let standard: SwiftUI.Animation = .easeInOut(duration: 0.25)
        static let smooth: SwiftUI.Animation = .spring(response: 0.35, dampingFraction: 0.85)
        static let drag: SwiftUI.Animation = .spring(response: 0.3, dampingFraction: 0.75)
        static let bouncy: SwiftUI.Animation = .spring(response: 0.4, dampingFraction: 0.7)
        static let slow: SwiftUI.Animation = .easeInOut(duration: 0.4)
    }

    // Sizes
    enum Size {
        static let sidebarWidth: CGFloat = 240
        static let listWidth: CGFloat = 290
        static let cardMinHeight: CGFloat = 40
        static let toolbarHeight: CGFloat = 44
        static let labelPillHeight: CGFloat = 6
        static let labelPillWidth: CGFloat = 32
        static let iconSize: CGFloat = 16
        static let flowNodeWidth: CGFloat = 200
        static let flowNodeMinHeight: CGFloat = 60
        static let commandPaletteWidth: CGFloat = 520
        static let filterPanelWidth: CGFloat = 260
        static let coverHeight: CGFloat = 6
    }
}

// MARK: - Color Palette

extension Color {
    static var cardBg: Color {
        Color(nsColor: NSColor.controlBackgroundColor)
    }

    static var listBg: Color {
        Color(nsColor: NSColor(calibratedRed: 0.94, green: 0.945, blue: 0.96, alpha: 1.0))
    }

    static var listBgDark: Color {
        Color(nsColor: NSColor(calibratedRed: 0.15, green: 0.155, blue: 0.18, alpha: 1.0))
    }

    static var sidebarBg: Color {
        Color(nsColor: NSColor.windowBackgroundColor)
    }

    static var subtleText: Color {
        Color(nsColor: NSColor.secondaryLabelColor)
    }

    static var tertiaryText: Color {
        Color(nsColor: NSColor.tertiaryLabelColor)
    }

    static var separatorLine: Color {
        Color(nsColor: NSColor.separatorColor)
    }

    static var hoverHighlight: Color {
        Color(nsColor: NSColor.unemphasizedSelectedContentBackgroundColor)
    }

    static var overdueBg: Color {
        Color(red: 0.95, green: 0.30, blue: 0.30).opacity(0.15)
    }

    static var dueSoonBg: Color {
        Color(red: 0.95, green: 0.75, blue: 0.20).opacity(0.20)
    }

    static var flowGridLine: Color {
        Color.primary.opacity(0.04)
    }

    static var flowGridDot: Color {
        Color.primary.opacity(0.10)
    }

    static var flowEdge: Color {
        Color.primary.opacity(0.25)
    }
}

// MARK: - View Modifiers

struct CardStyle: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? Color(white: 0.18) : .white)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
            .shadow(color: DS.Shadow.color, radius: DS.Shadow.radius, y: DS.Shadow.y)
    }
}

struct CardStyleElevated: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? Color(white: 0.20) : .white)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .shadow(color: DS.Shadow.colorMedium, radius: DS.Shadow.radiusMedium, y: DS.Shadow.yMedium)
    }
}

struct ListContainerStyle: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? Color.listBgDark : Color.listBg)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
    }
}

struct HoverableStyle: ViewModifier {
    @State private var isHovered = false
    var cornerRadius: CGFloat = DS.Radius.md

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(isHovered ? Color.hoverHighlight : Color.clear)
            )
            .onHover { hovering in
                withAnimation(DS.Animation.quick) {
                    isHovered = hovering
                }
            }
    }
}

struct GlassStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.xl))
            .shadow(color: DS.Shadow.colorHeavy, radius: DS.Shadow.radiusHeavy, y: DS.Shadow.yHeavy)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }

    func cardStyleElevated() -> some View {
        modifier(CardStyleElevated())
    }

    func listContainerStyle() -> some View {
        modifier(ListContainerStyle())
    }

    func hoverable(cornerRadius: CGFloat = DS.Radius.md) -> some View {
        modifier(HoverableStyle(cornerRadius: cornerRadius))
    }

    func glassStyle() -> some View {
        modifier(GlassStyle())
    }
}
