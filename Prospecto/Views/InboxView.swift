import SwiftUI

struct InboxView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Layout.spacing) {
                    NotificationCard(
                        title: "Application submitted to TD Scholarship",
                        message: "Your application for the TD Community Leadership Scholarship was submitted successfully. We’ll let you know when there are updates.",
                        date: .now.addingTimeInterval(-3600),
                        isUnread: true
                    )

                    NotificationCard(
                        title: "Upload video interview for RBC Scholarship",
                        message: "The RBC Future Launch team has invited you to submit a short video interview. Upload it before the deadline to stay in the running.",
                        date: .now.addingTimeInterval(-86400 * 1),
                        isUnread: false
                    )

                    NotificationCard(
                        title: "New scholarship match found",
                        message: "You’ve unlocked a new match: the Canada Engineering Access Scholarship. It’s a strong fit for your current profile.",
                        date: .now.addingTimeInterval(-86400 * 5),
                        isUnread: false
                    )
                }
                .padding(.horizontal, Theme.Layout.padding)
                .padding(.vertical, Theme.Layout.spacing)
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationTitle("Inbox")
        }
    }
}

#Preview {
    InboxView()
}

