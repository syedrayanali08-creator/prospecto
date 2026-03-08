import Foundation
import Combine

@MainActor
class ScholarshipEngine: ObservableObject {
    @Published private(set) var scholarships: [Scholarship] = []
    @Published var userProfile: UserProfile?
    @Published var isLoading: Bool = false
    
    private let apiService = ScholarshipAPIService()

    init() {
        loadUserProfile()
        Task {
            await loadScholarships()
        }
    }

    // MARK: - Loading

    func loadScholarships() async {
        isLoading = true
        
        do {
            // Try fetching from real API first
            let fetched = try await apiService.fetchScholarships()
            self.scholarships = fetched
            print("Successfully loaded scholarships from API.")
        } catch {
            print("API request failed: \(error). Falling back to local JSON.")
            loadLocalScholarshipsFallback()
        }
        
        isLoading = false
    }
    
    private func loadLocalScholarshipsFallback() {
        guard let url = Bundle.main.url(forResource: "scholarships", withExtension: "json") else {
            print("Missing scholarships.json fallback")
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            scholarships = try decoder.decode([Scholarship].self, from: data)
            print("Successfully loaded scholarships from local fallback.")
        } catch {
            print("Failed to decode scholarships.json fallback: \(error)")
        }
    }

    private func loadUserProfile() {
        // Stub profile for now
        userProfile = UserProfile(
            id: UUID(),
            firstName: "Rayan",
            lastName: "Ali",
            age: 21,
            university: "University of Waterloo",
            program: "Software Engineering",
            gradeLevel: "12",
            fieldOfStudy: "Computer Science",
            province: "ON",
            targetStartYear: Calendar.current.component(.year, from: .now) + 1,
            osapEligible: true,
            estimatedTuition: 18000,
            savingsBalance: 2500,
            osapBalance: 11000,
            currentScholarships: 2000,
            otherFunding: 1500,
            osapGrants: 4500,
            gpa: 3.8,
            income: 65000,
            ethnicity: "South Asian",
            firstGen: true,
            citizenship: "Canadian",
            major: "Computer Science",
            interests: ["AI", "Startups", "Scholarships"]
        )
    }

    // MARK: - Matching

    func calculateMatchScore(user: UserProfile, scholarship: Scholarship) -> Int {
        var score: Double = 0

        // GPA component (0–50)
        if user.gpa >= scholarship.minGPA {
            // Closer to 4.0 gives slightly higher score
            let normalized = min((user.gpa - scholarship.minGPA) / max(0.1, 4.0 - scholarship.minGPA), 1.0)
            score += 30 + normalized * 20
        }

        // Income component (0–30)
        if user.income <= scholarship.incomeLimit {
            score += 30
        } else {
            // Partial credit if within 25% above limit
            let over = Double(user.income - scholarship.incomeLimit)
            let limit = Double(scholarship.incomeLimit)
            if over <= limit * 0.25 {
                let factor = max(0, 1 - over / (limit * 0.25))
                score += 30 * factor
            }
        }

        // Field match component (0–20)
        let anyField = scholarship.field.lowercased().contains("any")
        let majorMatch = user.major.lowercased()
        let fieldMatch = scholarship.field.lowercased()

        if anyField {
            score += 10
        }

        if fieldMatch.contains(majorMatch) || majorMatch.contains(fieldMatch) {
            score += 20
        }

        return Int(max(0, min(100, score.rounded())))
    }

    func filterScholarships(user: UserProfile) -> [Scholarship] {
        scholarships
            .map { scholarship in
                (scholarship, calculateMatchScore(user: user, scholarship: scholarship))
            }
            .filter { $0.1 > 0 }
            .sorted {
                let p0 = $0.0.statusPriority
                let p1 = $1.0.statusPriority
                if p0 != p1 {
                    return p0 < p1
                }
                return $0.1 > $1.1
            }
            .map { $0.0 }
    }
    
    // MARK: - Match Explanations ("Why You Match")
    func generateMatchExplanation(user: UserProfile, scholarship: Scholarship) -> String {
        var reasons: [String] = []
        
        let score = calculateMatchScore(user: user, scholarship: scholarship)
        
        // 1. GPA Check
        if user.gpa >= scholarship.minGPA {
            reasons.append("your GPA (\(String(format: "%.1f", user.gpa))) meets the requirement")
        }
        
        // 2. Income Check
        if user.income <= scholarship.incomeLimit {
            reasons.append("your estimated income qualifies")
        } else {
            let limit = Double(scholarship.incomeLimit)
            let over = Double(user.income - scholarship.incomeLimit)
            if over <= limit * 0.25 {
                reasons.append("your income is close enough for partial consideration")
            }
        }
        
        // 3. Field of Study Check
        let anyField = scholarship.field.lowercased().contains("any")
        let majorMatch = user.major.lowercased()
        let fieldMatch = scholarship.field.lowercased()
        
        if fieldMatch.contains(majorMatch) || majorMatch.contains(fieldMatch) {
            reasons.append("your major in \(user.major) matches their preferred field")
        } else if anyField {
            reasons.append("it accepts applicants from any field of study")
        }
        
        guard !reasons.isEmpty else {
            return "You are a partial match for this scholarship."
        }
        
        var explanation = "You are a \(score)% match because "
        if reasons.count == 1 {
            explanation += reasons[0] + "."
        } else if reasons.count == 2 {
            explanation += reasons[0] + " and " + reasons[1] + "."
        } else {
            let last = reasons.removeLast()
            explanation += reasons.joined(separator: ", ") + ", and " + last + "."
        }
        
        return explanation
    }

    // MARK: - Tuition

    func calculateTuitionGap(
        tuition: Double,
        residence: Double,
        books: Double,
        osapLoan: Double
    ) -> Double {
        let totalCost = tuition + residence + books
        return max(0, totalCost - osapLoan)
    }
}

