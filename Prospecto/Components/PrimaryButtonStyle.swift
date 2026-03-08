import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .background(Color.red)
            .foregroundColor(.white)
            .font(Typography.buttonText)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .shadow(color: Color.red.opacity(configuration.isPressed ? 0.2 : 0.35),
                    radius: configuration.isPressed ? 8 : 14,
                    x: 0,
                    y: configuration.isPressed ? 4 : 10)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

