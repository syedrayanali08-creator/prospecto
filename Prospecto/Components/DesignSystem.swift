import SwiftUI

enum Theme {
    enum Colors {
        static let primary = Color.white
        static let accent = Color.red
        static let highlight = Color.yellow
        
        // System backgrounds
        static let background = Color(.systemGroupedBackground)
        static let cardBackground = Color(.systemBackground)
        static let textPrimary = Color.primary
        static let textSecondary = Color.secondary
    }
    
    enum Layout {
        static let cornerRadius: CGFloat = 16
        static let smallCornerRadius: CGFloat = 10
        static let padding: CGFloat = 20
        static let spacing: CGFloat = 24
        static let smallSpacing: CGFloat = 12
    }
    
    enum Shadows {
        static func applyCardShadow(to view: some View) -> some View {
            view.shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 6)
        }
    }
}

// Custom modifier for the card style
struct CardStyleModifier: ViewModifier {
    func body(content: Content) -> some View {
        Theme.Shadows.applyCardShadow(to:
            content
                .background(
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius, style: .continuous)
                        .fill(Theme.Colors.cardBackground)
                )
        )
    }
}

extension View {
    func cardStyle() -> some View {
        self.modifier(CardStyleModifier())
    }
}
