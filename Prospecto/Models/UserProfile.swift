import Foundation

struct UserProfile: Identifiable, Codable {
    let id: UUID
    var firstName: String
    var lastName: String
    var age: Int
    var university: String
    var program: String
    
    var gradeLevel: String
    var fieldOfStudy: String
    var province: String
    var targetStartYear: Int
    var osapEligible: Bool
    var estimatedTuition: Int
    var savingsBalance: Int
    var osapBalance: Int
    var currentScholarships: Int
    var otherFunding: Int
    var osapGrants: Int
    
    var gpa: Double
    var income: Int
    var ethnicity: String
    var firstGen: Bool
    var citizenship: String
    
    var major: String
    var interests: [String]
}

