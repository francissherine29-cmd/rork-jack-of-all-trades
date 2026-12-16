import SwiftUI

enum Theme {
    static let cyan = Color(hex: "#0891B2")
    static let background = Color(hex: "#F8FAFC")
    static let textDark = Color(hex: "#0F172A")
    static let textMuted = Color(hex: "#64748B")
    static let textBody = Color(hex: "#475569")
    static let amber = Color(hex: "#F59E0B")
    static let green = Color(hex: "#22C55E")
    static let red = Color(hex: "#DC2626")
    static let chipBg = Color(hex: "#F1F5F9")
    static let border = Color(hex: "#E2E8F0")
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

extension ServiceCategory {
    var accent: Color { Color(hex: color) }
    var light: Color { Color(hex: bgLight) }
}

/// Navigation targets shared by every tab.
enum Route: Hashable {
    case category(String)
    case provider(String)
    case register
    case privacy
    case allServices
    case savedServices
    case paymentMethods
    case notifications
    case savedAddresses
    case help
}

/// Pill-shaped filter chip used across screens.
struct ChipButton: View {
    let label: String
    let selected: Bool
    var color: Color = Theme.cyan
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(LocalizedStringKey(label))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(selected ? .white : Theme.textMuted)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(selected ? color : Theme.chipBg, in: Capsule())
                .overlay(Capsule().stroke(selected ? color : Theme.border, lineWidth: 1))
        }
        .buttonStyle(PressableStyle())
        .sensoryFeedback(.selection, trigger: selected)
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct CardBackground: ViewModifier {
    var radius: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .background(.white, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
    }
}

extension View {
    func card(radius: CGFloat = 16) -> some View { modifier(CardBackground(radius: radius)) }

    /// Colored, always-visible navigation bar with white title and back button.
    func coloredNavBar(_ color: Color) -> some View {
        self
            .toolbarBackground(color, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

/// Wraps rows into lines, like a flow layout.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, width: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            width = max(width, x - spacing)
        }
        return CGSize(width: width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
