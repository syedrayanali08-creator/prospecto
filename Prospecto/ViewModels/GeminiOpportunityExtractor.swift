import Foundation

struct ExtractedScholarship: Codable {
    let name: String
    let amount: Int
    let deadline: String
    let description: String
    let requirements: [String]
    let field: String
}

class GeminiOpportunityExtractor {
    let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent"
    
    // Insert your Gemini prompt here for extracting scholarship data from webpage text
    // Example: "Extract scholarship details from the following text and return as JSON matching the ExtractedScholarship schema."
    let promptTemplate = """
    Extract scholarship details from the following text and return structured JSON.
    The JSON should match this schema:
    {
      "name": "String",
      "amount": "Int",
      "deadline": "YYYY-MM-DD",
      "description": "String",
      "requirements": ["String"],
      "field": "String"
    }
    
    Raw Webpage Text:
    """
    
    // Structs matching the exact Gemini JSON response format for a generateContent call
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
    
    /// Extracts a structured Scholarship object from raw webpage text
    func extractOpportunity(from rawText: String) async throws -> Scholarship? {
        guard let apiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"], !apiKey.isEmpty else {
            print("Missing GEMINI_API_KEY in environment variables.")
            return nil
        }
        
        guard let url = URL(string: "\(endpoint)?key=\(apiKey)") else {
            return nil
        }
        
        let prompt = "\(promptTemplate)\n\(rawText)"
        
        let requestPayload = GeminiRequestPayload(contents: [
            .init(role: "user", parts: [.init(text: prompt)])
        ])
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: try JSONEncoder().encode(requestPayload))
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            return nil
        }
        
        let geminiResponse = try JSONDecoder().decode(GeminiResponsePayload.self, from: data)
        guard let text = geminiResponse.candidates.first?.content.parts.first?.text else {
            return nil
        }
        
        // Sanitize the response string since Gemini often returns markdown formatting
        var jsonString = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if jsonString.hasPrefix("```json") {
            jsonString = String(jsonString.dropFirst("```json".count))
        } else if jsonString.hasPrefix("```") {
            jsonString = String(jsonString.dropFirst("```".count))
        }
        
        if jsonString.hasSuffix("```") {
            jsonString = String(jsonString.dropLast("```".count))
        }
        jsonString = jsonString.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let jsonData = jsonString.data(using: .utf8) else { return nil }
        
        do {
            let extracted = try JSONDecoder().decode(ExtractedScholarship.self, from: jsonData)
            
            // Re-format into the domain's Scholarship model format
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let date = formatter.date(from: extracted.deadline) ?? Date()
            
            return Scholarship(
                id: UUID(),
                name: extracted.name,
                amount: extracted.amount,
                deadline: date,
                minGPA: 0.0, // Assuming 0 as fallback or extracted later
                incomeLimit: 200000,
                field: extracted.field,
                description: extracted.description,
                requiredActions: extracted.requirements
            )
            
        } catch {
            print("Failed to decode extracted JSON: \(error)")
            return nil
        }
    }
}
