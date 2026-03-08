import SwiftUI

struct AutoApplyPanel: View {
    @ObservedObject var agent: AutoApplyAgent
    @EnvironmentObject var engine: ScholarshipEngine
    
    @Namespace private var animation
    
    var body: some View {
        ZStack {
            if agent.isPanelExpanded {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .onTapGesture {
                        if agent.currentState == .finished || agent.currentState == .idle {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                agent.closeWorkflow()
                            }
                        }
                    }
                
                expandedView
                    .matchedGeometryEffect(id: "autoApplyBase", in: animation)
                    .transition(.opacity)
            } else {
                collapsedButton
                    .matchedGeometryEffect(id: "autoApplyBase", in: animation)
            }
        }
    }
    
    // MARK: - Collapsed Button
    private var collapsedButton: some View {
        Button {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                if let user = engine.userProfile {
                    agent.startWorkflow(user: user, scholarships: engine.scholarships)
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundColor(Theme.Colors.primary)
                Text("Auto AI Apply")
                    .font(Typography.buttonText)
                    .foregroundColor(Theme.Colors.primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                LinearGradient(colors: [Theme.Colors.accent, Theme.Colors.accent.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .clipShape(Capsule())
            .shadow(color: Theme.Colors.accent.opacity(0.4), radius: 8, x: 0, y: 4)
        }
    }
    
    // MARK: - Expanded UI
    private var expandedView: some View {
        VStack(spacing: 0) {
            // Close Button
            HStack {
                Spacer()
                if agent.currentState == .finished || agent.currentState == .idle {
                    Button {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            agent.closeWorkflow()
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .padding()
                }
            }
            .frame(height: 44)
            
            if agent.currentState == .finished {
                reviewDashboard
            } else {
                radialProgressView
            }
        }
        .frame(maxWidth: 360, maxHeight: 500)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Theme.Colors.cardBackground)
                .shadow(color: Color.black.opacity(0.3), radius: 30, x: 0, y: 15)
        )
        .padding(.horizontal, 24)
    }
    
    // MARK: - Radial Progress view
    private var radialProgressView: some View {
        VStack(spacing: 32) {
            Text("AI Auto Apply")
                .font(Typography.sectionTitle)
                .foregroundColor(Theme.Colors.textPrimary)
            
            ZStack {
                Circle()
                    .stroke(Theme.Colors.background, lineWidth: 8)
                    .frame(width: 160, height: 160)
                
                Circle()
                    .trim(from: 0, to: isFinished ? 1 : 0.8)
                    .stroke(
                        AngularGradient(colors: [Theme.Colors.accent, .purple], center: .center),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(agent.currentState == .finished ? 0 : (agent.elapsedTime * 90)))
                    .animation(agent.currentState == .finished ? .easeInOut : .linear(duration: 1.0), value: agent.elapsedTime)
                
                VStack(spacing: 8) {
                    Text(timeString(from: agent.elapsedTime))
                        .font(Typography.largeTitle)
                        .foregroundColor(Theme.Colors.textPrimary)
                        .monospacedDigit()
                    
                    Text(agent.currentState.rawValue)
                        .font(Typography.captionText)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 100)
                }
            }
            
            VStack(spacing: 8) {
                Text("Applications Prepared: \(agent.preparedApplications.count)")
                    .font(Typography.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                if agent.preparedApplications.count > 0 {
                    Text("Drafting essays using Gemini-Pro...")
                        .font(Typography.captionText)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            Spacer()
        }
        .padding(.bottom, 32)
    }
    
    // MARK: - Review Dashboard
    private var reviewDashboard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Applications Ready for Review")
                .font(Typography.sectionTitle)
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.horizontal, 24)
            
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(agent.preparedApplications) { app in
                        ApplicationReviewCard(app: app)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }
    
    private var isFinished: Bool {
        agent.currentState == .finished
    }
    
    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct ApplicationReviewCard: View {
    let app: PreparedApplication
    @State private var showPreview = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(app.scholarshipName)
                    .font(Typography.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .lineLimit(1)
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
            
            Button {
                withAnimation { showPreview.toggle() }
            } label: {
                HStack {
                    Text(showPreview ? "Hide Preview" : "View Essay Preview")
                        .font(Typography.captionText)
                    Spacer()
                    Image(systemName: showPreview ? "chevron.up" : "chevron.down")
                }
                .foregroundColor(Theme.Colors.textSecondary)
            }
            
            if showPreview {
                Text(app.essayDraft)
                    .font(Typography.bodyText)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .padding()
                    .background(Theme.Colors.background)
                    .cornerRadius(8)
            }
            
            Button {
                // Submit Action
            } label: {
                Text("Submit Application")
                    .font(Typography.buttonText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.green.opacity(0.15))
                    .foregroundColor(.green)
                    .cornerRadius(12)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.Colors.cardBackground)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
    }
}
