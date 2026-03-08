import SwiftUI

struct SettingsView: View {
    @Binding var isDarkMode: Bool
    @State private var notificationsEnabled = true

    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("APP SETTINGS").font(Typography.captionText)) {
                    Toggle("Dark Mode", isOn: $isDarkMode)
                        .tint(Theme.Colors.accent)
                    Toggle("Notifications", isOn: $notificationsEnabled)
                        .tint(Theme.Colors.accent)
                }

                Section(header: Text("ACCOUNT").font(Typography.captionText)) {
                    HStack {
                        Text("Email")
                        Spacer()
                        Text("student@prospecto.com")
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Button("Sign Out") {
                        // Sign out action
                    }
                    .foregroundColor(Theme.Colors.accent)
                }

                Section(header: Text("APP INFORMATION").font(Typography.captionText)) {
                    Button("Privacy Policy") {
                        // Open privacy policy
                    }
                    .foregroundColor(Theme.Colors.textPrimary)
                    
                    Button("Terms of Service") {
                        // Open terms
                    }
                    .foregroundColor(Theme.Colors.textPrimary)
                }
                
                // Footer
                VStack(spacing: 4) {
                    Text("Prospecto")
                        .font(Typography.logoText)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text("Version 1.0.0")
                        .font(Typography.captionText)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .padding(.top, 24)
            }
            .font(Typography.bodyText)
            .scrollContentBackground(.hidden)
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView(isDarkMode: .constant(false))
}
