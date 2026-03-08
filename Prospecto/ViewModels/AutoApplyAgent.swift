import Foundation
import Combine

struct PreparedApplication: Identifiable, Equatable {
    let id = UUID()
    let scholarshipId: UUID
    let scholarshipName: String
    let essayDraft: String
}

enum AutoApplyState: String {
    case idle = "Ready"
    case scanning = "Scanning scholarships..."
    case checking = "Matching eligibility..."
    case drafting = "Generating essays..."
    case preparing = "Preparing applications..."
    case finished = "Applications Ready for Review"
}

@MainActor
class AutoApplyAgent: ObservableObject {
    @Published var currentState: AutoApplyState = .idle
    @Published var preparedApplications: [PreparedApplication] = []
    @Published var elapsedTime: TimeInterval = 0
    @Published var isPanelExpanded = false
    
    private var timer: Timer?
    
    private struct GeminiRequestPayload: Codable {
        struct Content: Codable {
            struct Part: Codable { let text: String }
            let role: String
            let parts: [Part]
        }
        let contents: [Content]
    }
    
    private struct GeminiResponsePayload: Codable {
        struct Candidate: Codable {
            struct Content: Codable {
                struct Part: Codable { let text: String }
                let parts: [Part]
            }
            let content: Content
        }
        let candidates: [Candidate]
    }
    
    func testGeminiConnection() async {
        let apiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
        if apiKey.isEmpty {
            print("Gemini API key missing. Add GEMINI_API_KEY in Xcode scheme environment variables.")
            return
        } else {
            print("Gemini API key loaded successfully.")
        }
        
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-pro:generateContent?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            print("Invalid Gemini URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": "Respond with CONNECTED if this request works."]
                    ]
                ]
            ]
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("Invalid response")
                return
            }
            
            print("Gemini status code:", httpResponse.statusCode)
            
            if httpResponse.statusCode == 200 {
                let jsonStr = String(data: data, encoding: .utf8) ?? "Failed to decode raw response."
                print("Gemini response:", jsonStr)
                print("Gemini API connection successful.")
            } else {
                switch httpResponse.statusCode {
                case 401: print("Error 401: API key invalid")
                case 403: print("Error 403: Gemini API not enabled")
                case 404: print("Error 404: Incorrect endpoint")
                case 429: print("Error 429: Rate limit exceeded")
                case 500: print("Error 500: Server error")
                default: print("Unhandled Error: Code \(httpResponse.statusCode)")
                }
            }
        } catch {
            print("Gemini request error:", error)
        }
    }
    
    func startWorkflow(user: UserProfile, scholarships: [Scholarship]) {
        self.isPanelExpanded = true
        guard self.currentState == .idle || self.currentState == .finished else { return }
        
        self.currentState = .scanning
        self.preparedApplications = []
        self.elapsedTime = 0
        
        self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor [weak self] in
                self?.elapsedTime += 1
            }
        }
        
        Task {
            await runWorkflow(user: user, scholarships: scholarships)
        }
    }
    
    func closeWorkflow() {
        self.isPanelExpanded = false
        if self.currentState == .finished {
            self.currentState = .idle
        }
    }
    
    private func runWorkflow(user: UserProfile, scholarships: [Scholarship]) async {
        // Step 1: Fetch/Scan
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        self.currentState = .checking
        
        // Step 2 & 3: Match and Check Eligibility
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        let eligible = scholarships.filter { $0.statusPriority.rawValue <= 1 }
        // We limit to top 2 to avoid exhausting API timing limits during UX flow
        let targetScholarships = Array(eligible.prefix(2))
        
        // Step 4: Draft Essays
        self.currentState = .drafting
        for scholarship in targetScholarships {
            let draft = await generateEssay(user: user, scholarship: scholarship)
            let application = PreparedApplication(
                scholarshipId: scholarship.id,
                scholarshipName: scholarship.name,
                essayDraft: draft
            )
            self.preparedApplications.append(application)
        }
        
        // Step 5: Preparing Packets
        self.currentState = .preparing
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Finished
        self.timer?.invalidate()
        self.timer = nil
        self.currentState = .finished
    }
    
    private func generateEssay(user: UserProfile, scholarship: Scholarship) async -> String {
        let apiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
        print("Sending Gemini request...")
        print("API key present:", !apiKey.isEmpty)
        
        if apiKey.isEmpty {
            print("Gemini API key missing from environment variables.")
            // Mock delay fallback
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            return "This is an AI-generated essay draft for \(scholarship.name). It emphasizes your major in \(user.major) and your strong GPA of \(user.gpa). Since the Gemini API key was not found in the environment, this serves as a placeholder ensuring local hackathon compilation stability."
        }
        
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-pro:generateContent?key=\(apiKey)"
        guard let url = URL(string: urlString) else { return "Internal System Error" }
        
        let promptTemplate = """
        You are an expert AI scholarship assistant writing an application essay draft.
        Write a concise, 150-word essay draft for the following scholarship based on the student's profile.
        Make it sound professional, confident, and directly aligned with the scholarship's field or goals.
        """
        
        let profileText = """
        Student: \(user.firstName) \(user.lastName)
        Major: \(user.major)
        GPA: \(user.gpa)
        """
        
        let scholarshipText = """
        Scholarship: \(scholarship.name)
        Description: \(scholarship.description)
        """
        
        let finalPrompt = [promptTemplate, profileText, scholarshipText].joined(separator: "\n\n")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": finalPrompt]
                    ]
                ]
            ]
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                return "Invalid response"
            }
            
            print("Gemini status code: \(httpResponse.statusCode)")
            
            let responseString = String(data: data, encoding: .utf8) ?? ""
            print("Gemini response:", responseString)
            
            if httpResponse.statusCode != 200 {
                return "Error configuring AI request. Code: \(httpResponse.statusCode)"
            }
            
            let geminiResponse = try JSONDecoder().decode(GeminiResponsePayload.self, from: data)
            return geminiResponse.candidates.first?.content.parts.first?.text ?? "API produced empty draft."
        } catch {
            print("Gemini request error:", error)
            return "Failed to draft essay: \(error.localizedDescription)"
        }
    }
}
