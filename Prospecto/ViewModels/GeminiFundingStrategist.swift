import Foundation
import Combine

struct StrategyOpportunity: Codable, Equatable {
    let id: UUID
    let rankingReason: String
}

struct FundingStrategy: Codable, Equatable {
    let rankedOpportunities: [StrategyOpportunity]
    let estimatedTotalContribution: Int
    let overallStrategyAdvice: String
}

class GeminiFundingStrategist: ObservableObject {
    @Published var currentStrategy: FundingStrategy? = nil
    @Published var isGenerating = false
    @Published var errorMsg: String? = nil
    
    private let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent"
    
    // Internal struct to match the exact JSON body for the API
    private struct GeminiRequestPayload: Codable {
        struct Content: Codable {
            struct Part: Codable {
                let text: String
            }
            let role: String
            let parts: [Part]
        }
        let contents: [Content]
    }
    
    private struct GeminiResponsePayload: Codable {
        struct Candidate: Codable {
            struct Content: Codable {
                struct Part: Codable {
                    let text: String
                }
                let parts: [Part]
            }
            let content: Content
        }
        let candidates: [Candidate]
    }
    
    @MainActor
    func generateStrategy(for user: UserProfile, tuitionGap: Double, eligibleScholarships: [Scholarship]) async {
        guard !eligibleScholarships.isEmpty else {
            self.errorMsg = "No eligible scholarships to strategize."
            return
        }
        
        // Use ProcessInfo to read environment key
        guard let apiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"], !apiKey.isEmpty else {
            self.errorMsg = "Missing GEMINI_API_KEY in environment variables."
            return
        }
        
        guard let url = URL(string: "\(endpoint)?key=\(apiKey)") else {
            self.errorMsg = "Invalid API Endpoint."
            return
        }
        
        self.isGenerating = true
        self.errorMsg = nil
        
        let promptTemplate = """
        You are an expert financial advisor for students.
        Analyze the following student profile, their remaining tuition gap, and the list of eligible scholarships.
        Provide a customized, prioritized funding strategy to bridge the tuition gap.
        
        Structure your response strictly as JSON matching this schema:
        {
            "rankedOpportunities": [
                {
                    "id": "String (Exact UUID from input)",
                    "rankingReason": "String (Why this is ranked here, max 20 words)"
                }
            ],
            "estimatedTotalContribution": Int,
            "overallStrategyAdvice": "String (A 2-3 sentence strategic summary on how to tackle this gap)"
        }
        """
        
        let profileText = """
        Student Profile:
        Grade: \(user.gradeLevel)
        GPA: \(user.gpa)
        Income: $\(user.income)
        Major: \(user.major)
        Province: \(user.province)
        Interests: \(user.interests.joined(separator: ", "))
        
        Remaining Tuition Gap: $\(Int(tuitionGap))
        """
        
        let optionsText = eligibleScholarships.map { s in
            "ID: \(s.id.uuidString) | Name: \(s.name) | Amount: $\(s.amount) | Deadline: \(s.deadline) | Field: \(s.field)"
        }.joined(separator: "\n")
        
        let finalPrompt = "\(promptTemplate)\n\n\(profileText)\n\nEligible Scholarships:\n\(optionsText)"
        
        let requestPayload = GeminiRequestPayload(contents: [
            .init(role: "user", parts: [.init(text: finalPrompt)])
        ])
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: try JSONEncoder().encode(requestPayload))
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                self.errorMsg = "API returned status code \(httpResponse.statusCode)"
                self.isGenerating = false
                return
            }
            
            let geminiResponse = try JSONDecoder().decode(GeminiResponsePayload.self, from: data)
            guard let textResponse = geminiResponse.candidates.first?.content.parts.first?.text else {
                self.errorMsg = "Invalid text response from Gemini."
                self.isGenerating = false
                return
            }
            
            var jsonString = textResponse.trimmingCharacters(in: .whitespacesAndNewlines)
            if jsonString.hasPrefix("```json") {
                jsonString = String(jsonString.dropFirst("```json".count))
            } else if jsonString.hasPrefix("```") {
                jsonString = String(jsonString.dropFirst("```".count))
            }
            if jsonString.hasSuffix("```") {
                jsonString = String(jsonString.dropLast("```".count))
            }
            jsonString = jsonString.trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard let jsonData = jsonString.data(using: .utf8) else {
                self.errorMsg = "Extracted data is not parsable UTF8."
                self.isGenerating = false
                return
            }
            
            let strategy = try JSONDecoder().decode(FundingStrategy.self, from: jsonData)
            self.currentStrategy = strategy
            self.isGenerating = false
        } catch {
            self.errorMsg = "Failed to generate strategy: \\(error.localizedDescription)"
            self.isGenerating = false
        }
    }
}
