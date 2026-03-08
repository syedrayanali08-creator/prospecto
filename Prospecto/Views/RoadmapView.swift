import SwiftUI

struct RoadmapView: View {
    @EnvironmentObject var engine: ScholarshipEngine
    @StateObject private var strategist = GeminiFundingStrategist()
    @State private var hasRequestedStrategy = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Layout.spacing) {
                    AppHeader()

                    HStack(alignment: .bottom) {
                        Text("Scholarship Journey")
                            .font(Typography.largeTitle)
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        Spacer()
                    }
                    
                    let completedCount = engine.scholarships.filter { determineState(for: $0.deadline) == .completed }.count
                    let totalCount = engine.scholarships.count
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(completedCount) / \(totalCount) Completed")
                            .font(Typography.boldCaption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 6)
                                    .frame(maxWidth: geometry.size.width * 0.85)

                                if totalCount > 0 {
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .fill(Color.gray.opacity(0.8))
                                        .frame(height: 6)
                                        .frame(maxWidth: (geometry.size.width * 0.85) * CGFloat(completedCount) / CGFloat(totalCount))
                                }
                            }
                        }
                        .frame(height: 6)
                    }
                    .padding(.bottom, 8)

                    if strategist.isGenerating {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text("Analyzing your optimal funding strategy...")
                                .font(Typography.captionText)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    } else if let strategy = strategist.currentStrategy {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 4) {
                                Image(systemName: "brain")
                                    .foregroundColor(.purple)
                                Text("Strategic Plan")
                                    .font(Typography.headline)
                                    .foregroundColor(.purple)
                            }
                            Text(strategy.overallStrategyAdvice)
                                .font(Typography.bodyText)
                                .foregroundColor(Theme.Colors.textPrimary)
                            
                            HStack {
                                Text("Estimated Value:")
                                    .font(Typography.boldCaption)
                                Text("$\(strategy.estimatedTotalContribution.formatted())")
                                    .font(Typography.boldCaption)
                                    .foregroundColor(.green)
                            }
                            .padding(.top, 4)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius, style: .continuous)
                                .fill(Color.purple.opacity(0.1))
                        )
                    } else {
                        Text("Stay ahead of deadlines with a visual timeline of your scholarships.")
                            .font(Typography.bodyText)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }

                    VStack(spacing: 0) {
                        ForEach(Array(sortedScholarships.enumerated()), id: \.element.id) { index, scholarship in
                            RoadmapNodeView(
                                scholarship: scholarship,
                                isLast: index == sortedScholarships.count - 1,
                                nodeState: determineState(for: scholarship.deadline),
                                aiReasoning: strategist.currentStrategy?.rankedOpportunities.first(where: { $0.id == scholarship.id })?.rankingReason
                            )
                        }
                    }
                    .padding(.top, Theme.Layout.smallSpacing)
                }
                .padding(.horizontal, Theme.Layout.padding)
                .padding(.vertical, Theme.Layout.spacing)
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .task {
                if !hasRequestedStrategy {
                    hasRequestedStrategy = true
                    if let user = engine.userProfile {
                        let scholarships = engine.filterScholarships(user: user)
                        let gap = engine.calculateTuitionGap(tuition: Double(user.estimatedTuition), residence: 0, books: 0, osapLoan: Double(user.osapBalance))
                        await strategist.generateStrategy(for: user, tuitionGap: gap, eligibleScholarships: scholarships)
                    }
                }
            }
        }
    }

    private var sortedScholarships: [Scholarship] {
        if let strategy = strategist.currentStrategy {
            // Reorder the view based on AI's ranked IDs
            var lookup = [UUID: Scholarship]()
            for s in engine.scholarships { lookup[s.id] = s }
            
            var sortedOptions = [(Int, Scholarship)]()
            for (index, opp) in strategy.rankedOpportunities.enumerated() {
                if let mappedOption = lookup[opp.id] {
                    sortedOptions.append((index, mappedOption))
                }
            }
            return sortedOptions.sorted { s0, s1 in
                let p0 = s0.1.statusPriority
                let p1 = s1.1.statusPriority
                if p0 != p1 { return p0 < p1 }
                return s0.0 < s1.0
            }.map { $0.1 }
        } else {
            return engine.scholarships.sorted {
                let p0 = $0.statusPriority
                let p1 = $1.statusPriority
                if p0 != p1 { return p0 < p1 }
                return $0.deadline < $1.deadline
            }
        }
    }

    enum NodeState {
        case completed
        case available
        case locked
    }

    private func determineState(for deadline: Date) -> NodeState {
        let daysUntil = Calendar.current.dateComponents([.day], from: .now, to: deadline).day ?? 0
        if daysUntil < 0 {
            return .completed
        } else if daysUntil <= 60 {
            return .available
        } else {
            return .locked
        }
    }
}

struct RoadmapNodeView: View {
    let scholarship: Scholarship
    let isLast: Bool
    let nodeState: RoadmapView.NodeState
    let aiReasoning: String?
    
    @State private var isExpanded = false
    @State private var isPulsing = false

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Timeline Node & Path
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(nodeColor)
                        .frame(width: 16, height: 16)
                        .shadow(color: nodeState == .completed ? nodeColor.opacity(0.6) : .clear, radius: 8, x: 0, y: 0)
                        
                    if nodeState == .available {
                        Circle()
                            .stroke(nodeColor.opacity(0.5), lineWidth: 2)
                            .frame(width: 24, height: 24)
                            .scaleEffect(isPulsing ? 1.2 : 0.8)
                            .opacity(isPulsing ? 0 : 1)
                            .onAppear {
                                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                                    isPulsing = true
                                }
                            }
                    } else {
                        Circle()
                            .stroke(Theme.Colors.background, lineWidth: 3)
                            .frame(width: 16, height: 16)
                    }
                }
                .padding(.top, 4)

                if !isLast {
                    Rectangle()
                        .fill(nodeColor.opacity(0.3))
                        .frame(width: 3)
                        .frame(maxHeight: .infinity)
                        .cornerRadius(1.5)
                        .padding(.vertical, 4)
                }
            }
            
            // Content Card
            VStack(alignment: .leading, spacing: 8) {
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        if nodeState != .locked {
                            isExpanded.toggle()
                        }
                    }
                } label: {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(scholarship.name)
                                .font(Typography.headline)
                                .foregroundColor(nodeState == .locked ? Theme.Colors.textSecondary : Theme.Colors.textPrimary)
                                .lineLimit(isExpanded ? nil : 2)
                                .multilineTextAlignment(.leading)
                            
                            HStack(spacing: 12) {
                                HStack(spacing: 4) {
                                    Image(systemName: "calendar")
                                        .foregroundColor(nodeColor)
                                    Text(dateString(for: scholarship.deadline))
                                }

                                HStack(spacing: 4) {
                                    Image(systemName: "dollarsign.circle.fill")
                                        .foregroundColor(nodeState == .locked ? .gray : .green)
                                    Text("$\(scholarship.amount.formatted())")
                                }
                            }
                            .font(Typography.captionText)
                            .foregroundColor(Theme.Colors.textSecondary)
                        }
                        
                        Spacer()
                        
                        statusBadge
                    }
                }
                .buttonStyle(.plain)
                
                if isExpanded {
                    VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
                        Divider()
                            .padding(.vertical, 4)
                            
                        Text(scholarship.description)
                            .font(Typography.bodyText)
                            .foregroundColor(Theme.Colors.textPrimary)
                            
                        if let reason = aiReasoning {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 4) {
                                    Image(systemName: "brain")
                                        .foregroundColor(.purple)
                                    Text("Strategy Insight")
                                        .font(Typography.boldCaption)
                                        .foregroundColor(.purple)
                                }
                                Text(reason)
                                    .font(Typography.bodyText)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: Theme.Layout.smallCornerRadius, style: .continuous)
                                    .fill(Color.purple.opacity(0.1))
                            )
                        }
                             
                        if !scholarship.requiredActions.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Requirements")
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
                        
                        Button {
                            // Apply Action
                        } label: {
                            Text("Apply Now")
                                .font(Typography.buttonText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Theme.Colors.accent)
                                .foregroundColor(Theme.Colors.primary)
                                .cornerRadius(Theme.Layout.smallCornerRadius)
                        }
                        .padding(.top, 8)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius, style: .continuous)
                    .fill(Theme.Colors.cardBackground)
                    .shadow(color: nodeState == .completed ? Theme.Colors.accent.opacity(0.15) : Color.black.opacity(0.06), radius: 14, x: 0, y: 6)
            )
            .opacity(nodeState == .locked ? 0.6 : 1.0)
            .padding(.bottom, isLast ? 0 : Theme.Layout.spacing)
        }
    }
    
    private var nodeColor: Color {
        switch nodeState {
        case .completed: return .green
        case .available: return Theme.Colors.accent
        case .locked: return .gray
        }
    }
    
    private var statusBadge: some View {
        let (text, color) = badgeData
        return Text(text)
            .font(Typography.boldCaption)
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.12)))
    }
    
    private var badgeData: (String, Color) {
        switch nodeState {
        case .completed: return ("Completed", .green)
        case .available: return ("Available", Theme.Colors.accent)
        case .locked: return ("Locked", .gray)
        }
    }

    private func dateString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

#Preview {
    RoadmapView()
        .environmentObject(ScholarshipEngine())
}

