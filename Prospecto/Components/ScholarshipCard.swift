import SwiftUI

struct ScholarshipCard: View {
    let scholarship: Scholarship
    let matchScore: Int
    var matchExplanation: String? = nil

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            // Red accent line
            Rectangle()
                .fill(Theme.Colors.accent)
                .frame(height: 3)
                .cornerRadius(1.5)

            HStack(alignment: .top, spacing: Theme.Layout.smallSpacing) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(scholarship.name)
                        .font(Typography.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                        .lineLimit(2)

                    Text(scholarship.field)
                        .font(Typography.bodyText)
                        .foregroundColor(Theme.Colors.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text("$\(scholarship.amount.formatted())")
                        .font(Typography.headline)
                        .foregroundColor(Theme.Colors.textPrimary)

                    matchBadge
                }
            }

            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .imageScale(.small)
                Text(deadlineString)
            }
            .font(Typography.captionText)
            .foregroundColor(Theme.Colors.textSecondary)

            if isExpanded {
                VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
                    // Engine-based Explanation
                    if let explanation = matchExplanation {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 4) {
                                Image(systemName: "sparkles")
                                    .foregroundColor(Theme.Colors.highlight)
                                Text("Match Reason")
                                    .font(Typography.boldCaption)
                                    .foregroundColor(Theme.Colors.textPrimary)
                            }
                            Text(explanation)
                                .font(Typography.bodyText)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Layout.smallCornerRadius, style: .continuous)
                                .fill(Theme.Colors.highlight.opacity(0.1))
                        )
                    }

                    Text(scholarship.description)
                        .font(Typography.bodyText)
                        .foregroundColor(Theme.Colors.textPrimary)

                    if !scholarship.requiredActions.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Required actions")
                                .font(Typography.boldCaption)
                                .foregroundColor(Theme.Colors.textSecondary)

                            ForEach(scholarship.requiredActions, id: \.self) { action in
                                HStack(alignment: .top, spacing: 6) {
                                    Circle()
                                        .fill(Theme.Colors.accent)
                                        .frame(width: 4, height: 4)
                                        .padding(.top, 5)
                                    Text(action)
                                        .font(Typography.captionText)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            }
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 4) {
                    Text(isExpanded ? "Hide Details" : "More Info")
                        .font(Typography.buttonText)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(Typography.boldCaption)
                }
                .foregroundColor(Theme.Colors.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(Theme.Layout.padding)
        .cardStyle()
    }

    private var deadlineString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: scholarship.deadline)
    }

    private var matchBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundColor(Theme.Colors.highlight)
                .imageScale(.small)

            Text("\(matchScore)%")
                .font(Typography.boldCaption)
                .foregroundColor(Theme.Colors.textPrimary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(Theme.Colors.accent.opacity(0.06))
        )
    }
}

#Preview {
    let scholarship = Scholarship(
        id: UUID(),
        name: "Sample Scholarship",
        amount: 5000,
        deadline: .now.addingTimeInterval(60 * 60 * 24 * 30),
        minGPA: 3.7,
        incomeLimit: 85000,
        field: "Computer Science",
        description: "For students entering computer science with strong academic performance and leadership in their community.",
        requiredActions: [
            "Transcript",
            "Short essay",
            "Reference letter"
        ]
    )

    return ScholarshipCard(
        scholarship: scholarship,
        matchScore: 88
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}


