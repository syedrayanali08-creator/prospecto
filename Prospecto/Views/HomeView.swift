import SwiftUI

struct HomeView: View {
    @EnvironmentObject var engine: ScholarshipEngine
    @StateObject private var autoAgent = AutoApplyAgent()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Layout.spacing) {
                        AppHeader(showSubtitle: true)

                        if let user = engine.userProfile {
                            tuitionGapBanner(for: user)
                            
                            let matches = engine.filterScholarships(user: user)

                            if !matches.isEmpty {
                                Text("Recommended scholarships")
                                    .font(Typography.sectionTitle)
                                    .foregroundColor(Theme.Colors.textPrimary)

                                VStack(spacing: Theme.Layout.cornerRadius) {
                                    ForEach(matches) { scholarship in
                                        ScholarshipCard(
                                            scholarship: scholarship,
                                            matchScore: engine.calculateMatchScore(
                                                user: user,
                                                scholarship: scholarship
                                            ),
                                            matchExplanation: engine.generateMatchExplanation(
                                                user: user,
                                                scholarship: scholarship
                                            )
                                        )
                                    }
                                }
                            } else {
                                if engine.isLoading {
                                    ProgressView("Finding scholarships...")
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .padding()
                                } else {
                                    Text("No matches yet. Try updating your profile to see more scholarships.")
                                        .font(Typography.bodyText)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            }
                        } else {
                            Text("Add your profile details to see personalized scholarship matches.")
                                .font(Typography.bodyText)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    .padding(.horizontal, Theme.Layout.padding)
                    .padding(.vertical, Theme.Layout.spacing)
                }
                .background(Theme.Colors.background.ignoresSafeArea())
                
                // Auto AI Apply Flow Overlay
                AutoApplyPanel(agent: autoAgent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, autoAgent.isPanelExpanded ? 0 : 16)
                    .padding(.trailing, autoAgent.isPanelExpanded ? 0 : Theme.Layout.padding)
            }
        }
    }
    
    @ViewBuilder
    private func tuitionGapBanner(for user: UserProfile) -> some View {
        let matches = engine.filterScholarships(user: user)
        let totalMatchedAmount = matches.reduce(0) { $0 + $1.amount }
        
        let gap = engine.calculateTuitionGap(
            tuition: Double(user.estimatedTuition),
            residence: 0,
            books: 0,
            osapLoan: Double(user.osapBalance)
        )
        
        // Only show if there's a gap or significant scholarship funds matched
        if gap > 0 || totalMatchedAmount > 0 {
            VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
                HStack(spacing: 6) {
                    Image(systemName: "graduationcap.fill")
                        .foregroundColor(Theme.Colors.accent)
                    Text("Tuition Analysis")
                        .font(Typography.headline)
                        .foregroundColor(Theme.Colors.accent)
                }
                
                Text(bannerText(gap: gap, matched: Double(totalMatchedAmount)))
                    .font(Typography.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .lineSpacing(4)
                
                if totalMatchedAmount >= Int(gap) && gap > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("You have enough matches to cover your tuition!")
                            .font(Typography.boldCaption)
                            .foregroundColor(.green)
                    }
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
            .padding(.bottom, 8)
        }
    }
    
    private func bannerText(gap: Double, matched: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        formatter.currencyCode = "CAD"
        
        let matchedStr = formatter.string(from: NSNumber(value: matched)) ?? "$0"
        
        if gap > 0 {
            return "Prospecto found \(matchedStr) in scholarships that could eliminate your remaining tuition balance."
        } else {
            return "Prospecto found \(matchedStr) in potential funding for you."
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(ScholarshipEngine())
}

