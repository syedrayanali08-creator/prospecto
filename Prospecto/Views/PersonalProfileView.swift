import SwiftUI

struct PersonalProfileView: View {
    @EnvironmentObject var engine: ScholarshipEngine
    
    // UI State for Essay TextEditors
    @State private var essayPersonal = ""
    @State private var essayLeadership = ""
    @State private var essayCommunity = ""
    @State private var essayAcademic = ""
    @State private var essayCareer = ""
    
    @State private var showSaveConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: Theme.Layout.spacing) {
                    AppHeader()

                    if engine.userProfile != nil {
                        let userBinding = Binding(
                            get: { engine.userProfile! },
                            set: { engine.userProfile = $0 }
                        )

                        gapCalculationCard(for: engine.userProfile!)
                        
                        personalInfoCard(for: userBinding)
                        demographicInfoCard(for: userBinding)
                        financialInfoCard(for: userBinding)
                        osapInfoCard(for: userBinding)
                        essayPreparationCard()
                    } else {
                        Text("No profile data found.")
                            .font(Typography.bodyText)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                .padding(.horizontal, Theme.Layout.padding)
                .padding(.vertical, Theme.Layout.spacing)
                .padding(.bottom, 80) // Add padding for the sticky save button
            }
                
            // Sticky Save Button
            if engine.userProfile != nil {
                    VStack {
                        Spacer()
                        Button(action: saveProfile) {
                            Text("Save Profile")
                                .font(Typography.buttonText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Theme.Colors.accent)
                                .foregroundColor(Theme.Colors.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .shadow(color: Theme.Colors.accent.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal, Theme.Layout.padding)
                        .padding(.bottom, 16)
                        .background(
                            LinearGradient(gradient: Gradient(colors: [Theme.Colors.background.opacity(0), Theme.Colors.background]), startPoint: .top, endPoint: .bottom)
                                .ignoresSafeArea()
                        )
                    }
                }
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .alert("Profile Saved", isPresented: $showSaveConfirmation) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your information has been successfully updated.")
            }
        }
    }
    
    // MARK: - Cards
    
    @ViewBuilder
    private func gapCalculationCard(for user: UserProfile) -> some View {
        let totalOsap = Double(user.osapLoans + user.osapGrants)
        let otherFundingTotal = Double(user.currentScholarships + user.otherFunding)
        let gap = max(0, Double(user.estimatedTuition) - (totalOsap + otherFundingTotal))
        
        VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            HStack(spacing: 6) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(Theme.Colors.accent)
                Text("Remaining Tuition Gap")
                    .font(Typography.sectionTitle)
                    .foregroundColor(Theme.Colors.accent)
            }
            
            Divider().padding(.vertical, 4)
            
            VStack(spacing: 8) {
                summaryRow(label: "Estimated Tuition", amount: Double(user.estimatedTuition))
                summaryRow(label: "- Total OSAP", amount: totalOsap)
                summaryRow(label: "- Current Funding", amount: otherFundingTotal)
                
                Divider()
                
                HStack {
                    Text("Remaining Gap")
                        .font(Typography.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    Spacer()
                    Text("$\(gap.formatted())")
                        .font(Typography.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                .padding(.top, 4)
            }
        }
        .padding(Theme.Layout.padding)
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius, style: .continuous)
                .fill(Theme.Colors.accent.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius, style: .continuous)
                        .stroke(Theme.Colors.accent.opacity(0.2), lineWidth: 1)
                )
        )
    }

    private func personalInfoCard(for user: Binding<UserProfile>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            Text("BASIC INFORMATION")
                .font(Typography.boldCaption)
                .foregroundColor(Theme.Colors.textSecondary)
            
            VStack(spacing: 0) {
                editRow(label: "First Name", text: user.firstName)
                Divider()
                editRow(label: "Last Name", text: user.lastName)
                Divider()
                editRow(label: "Age", text: Binding(get: { String(user.age.wrappedValue) }, set: { if let val = Int($0) { user.age.wrappedValue = val } }), isNumeric: true)
                Divider()
                editRow(label: "University", text: user.university)
                Divider()
                editRow(label: "Program", text: user.program)
                Divider()
                editRow(label: "GPA", text: Binding(get: { String(user.gpa.wrappedValue) }, set: { if let val = Double($0) { user.gpa.wrappedValue = val } }), isNumeric: true)
            }
            .cardStyle()
        }
    }
    
    private func demographicInfoCard(for user: Binding<UserProfile>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            Text("DEMOGRAPHIC INFORMATION")
                .font(Typography.boldCaption)
                .foregroundColor(Theme.Colors.textSecondary)
            
            VStack(spacing: 0) {
                editRow(label: "Ethnicity / Race", text: user.ethnicity)
                Divider()
                Toggle("First Generation Student", isOn: user.firstGen)
                    .font(Typography.bodyText)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .tint(Theme.Colors.accent)
                Divider()
                editRow(label: "Citizenship Status", text: user.citizenship)
            }
            .cardStyle()
        }
    }
    
    private func financialInfoCard(for user: Binding<UserProfile>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            Text("FINANCIAL INFORMATION")
                .font(Typography.boldCaption)
                .foregroundColor(Theme.Colors.textSecondary)
            
            VStack(spacing: 0) {
                editRow(label: "Household Income", text: Binding(get: { String(user.income.wrappedValue) }, set: { if let val = Int($0) { user.income.wrappedValue = val } }), isNumeric: true)
                Divider()
                editRow(label: "Estimated Tuition", text: Binding(get: { String(user.estimatedTuition.wrappedValue) }, set: { if let val = Int($0) { user.estimatedTuition.wrappedValue = val } }), isNumeric: true)
                Divider()
                editRow(label: "Current Scholarships", text: Binding(get: { String(user.currentScholarships.wrappedValue) }, set: { if let val = Int($0) { user.currentScholarships.wrappedValue = val } }), isNumeric: true)
                Divider()
                editRow(label: "Other Funding", text: Binding(get: { String(user.otherFunding.wrappedValue) }, set: { if let val = Int($0) { user.otherFunding.wrappedValue = val } }), isNumeric: true)
            }
            .cardStyle()
        }
    }
    
    private func osapInfoCard(for user: Binding<UserProfile>) -> some View {
        let totalOsap = user.osapGrants.wrappedValue + user.osapBalance.wrappedValue
        
        return VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            Text("OSAP INFORMATION")
                .font(Typography.boldCaption)
                .foregroundColor(Theme.Colors.textSecondary)
            
            VStack(spacing: 0) {
                editRow(label: "OSAP Grants", text: Binding(get: { String(user.osapGrants.wrappedValue) }, set: { if let val = Int($0) { user.osapGrants.wrappedValue = val } }), isNumeric: true)
                Divider()
                editRow(label: "OSAP Loans", text: Binding(get: { String(user.osapBalance.wrappedValue) }, set: { if let val = Int($0) { user.osapBalance.wrappedValue = val } }), isNumeric: true)
                Divider()
                infoRow(label: "Total OSAP Funding", value: "$\(totalOsap.formatted())", isBold: true)
            }
            .cardStyle()
        }
    }
    
    // MARK: - Helpers

    private func infoRow(label: String, value: String, isBold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(Typography.bodyText)
                .foregroundColor(Theme.Colors.textSecondary)
            Spacer()
            Text(value)
                .font(isBold ? Typography.headline : Typography.bodyText)
                .foregroundColor(Theme.Colors.textPrimary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }

    private func editRow(label: String, text: Binding<String>, isNumeric: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(Typography.bodyText)
                .foregroundColor(Theme.Colors.textSecondary)
                .frame(width: 140, alignment: .leading)
            Spacer()
            TextField(label, text: text)
                .font(Typography.bodyText)
                .foregroundColor(Theme.Colors.textPrimary)
                .multilineTextAlignment(.trailing)
                .keyboardType(isNumeric ? .decimalPad : .default)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
    
    private func essayPreparationCard() -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            Text("ESSAY PREPARATION")
                .font(Typography.boldCaption)
                .foregroundColor(Theme.Colors.textSecondary)
            
            VStack(spacing: Theme.Layout.smallSpacing) {
                essayField(title: "Personal Story / Background", text: $essayPersonal)
                essayField(title: "Leadership Experience", text: $essayLeadership)
                essayField(title: "Community Impact", text: $essayCommunity)
                essayField(title: "Academic Goals", text: $essayAcademic)
                essayField(title: "Career Goals", text: $essayCareer)
            }
        }
    }

    private func essayField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Typography.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            TextEditor(text: text)
                .font(Typography.bodyText)
                .foregroundColor(Theme.Colors.textPrimary)
                .frame(minHeight: 100)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Theme.Colors.background)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Theme.Colors.textSecondary.opacity(0.2), lineWidth: 1)
                )
        }
        .cardStyle()
    }
    
    private func summaryRow(label: String, amount: Double) -> some View {
        HStack {
            Text(label)
                .font(Typography.bodyText)
                .foregroundColor(Theme.Colors.textSecondary)
            Spacer()
            Text("$\(amount.formatted())")
                .font(Typography.bodyText)
                .foregroundColor(Theme.Colors.textPrimary)
        }
    }
    
    private func saveProfile() {
        guard let user = engine.userProfile else { return }
        
        let payload = ProfilePayload(
            user_id: user.id.uuidString,
            name: "\(user.firstName) \(user.lastName)",
            school: user.university,
            grade: user.program,
            graduation_year: user.targetStartYear,
            gpa: user.gpa,
            intended_major: user.major,
            family_income: Double(user.income),
            financial_need: "High", // Fallback string approximation
            extracurriculars: essayCommunity,
            leadership_roles: essayLeadership,
            personal_story: essayPersonal,
            leadership_essay: essayLeadership,
            community_impact: essayCommunity,
            career_goals: essayCareer
        )
        
        // Hide keyboard
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        
        Task {
            do {
                let success = try await ProfileAPIService.shared.saveProfile(payload: payload)
                if success {
                    await MainActor.run {
                        showSaveConfirmation = true
                    }
                }
            } catch {
                print("Error saving profile: \(error)")
            }
        }
    }
}

// Ensure the UserProfile extensions match logic demands
private extension UserProfile {
    var osapLoans: Int { return self.osapBalance }
}

#Preview {
    PersonalProfileView()
        .environmentObject(ScholarshipEngine())
}
