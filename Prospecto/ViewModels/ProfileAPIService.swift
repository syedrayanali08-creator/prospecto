import Foundation

struct ProfilePayload: Codable {
    let user_id: String
    let name: String
    let school: String
    let grade: String
    let graduation_year: Int
    let gpa: Double
    let intended_major: String
    let family_income: Double
    let financial_need: String
    let extracurriculars: String
    let leadership_roles: String
    let personal_story: String
    let leadership_essay: String
    let community_impact: String
    let career_goals: String
}

class ProfileAPIService {
    static let shared = ProfileAPIService()
    private let baseURL = "http://localhost:3000/api/profile"
    
    private init() {}
    
    func saveProfile(payload: ProfilePayload) async throws -> Bool {
        guard let url = URL(string: "\(baseURL)/save") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let encoder = JSONEncoder()
        request.httpBody = try encoder.encode(payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            print("API Error: Non-200 response")
            return false
        }
        
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let success = json["success"] as? Bool {
            return success
        }
        
        return true
    }
}
