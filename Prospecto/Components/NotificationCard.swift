import SwiftUI

struct NotificationCard: View {
    let title: String
    let message: String
    let date: Date
    let isUnread: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Layout.smallSpacing) {
            ZStack {
                Circle()
                    .fill(Theme.Colors.accent.opacity(0.1))
                    .frame(width: 40, height: 40)

                Image(systemName: "star.fill")
                    .foregroundColor(Theme.Colors.highlight)
                    .imageScale(.medium)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title)
                        .font(Typography.headline)
                        .foregroundColor(Theme.Colors.textPrimary)

                    Spacer()

                    Text(relativeDate)
                        .font(Typography.captionText)
                        .foregroundColor(Theme.Colors.textSecondary)
                }

                Text(message)
                    .font(Typography.bodyText)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .lineLimit(3)
            }

            if isUnread {
                Circle()
                    .fill(Theme.Colors.accent)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(Theme.Layout.padding)
        .cardStyle()
        .scaleEffect(1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: isUnread)
    }

    private var relativeDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: .now)
    }
}

#Preview {
    VStack(spacing: 16) {
        NotificationCard(
            title: "New match: STEM Excellence Award",
            message: "You’re a 92% match for the Prospecto STEM Excellence Award. Deadline is coming up soon.",
            date: .now.addingTimeInterval(-3600),
            isUnread: true
        )
        NotificationCard(
            title: "Reminder: OSAP profile",
            message: "Finish your OSAP profile to see how much funding you could receive.",
            date: .now.addingTimeInterval(-86400 * 2),
            isUnread: false
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}

