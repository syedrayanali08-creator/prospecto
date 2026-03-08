import Foundation

struct Scholarship: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var amount: Int
    var deadline: Date
    var minGPA: Double
    var incomeLimit: Int
    var field: String
    var description: String
    var requiredActions: [String]
    
    enum PriorityState: Int, Comparable {
        case pending = 2
        case inProgress = 0
        case completed = 1
        
        static func < (lhs: PriorityState, rhs: PriorityState) -> Bool {
            return lhs.rawValue < rhs.rawValue
        }
    }
    
    var statusPriority: PriorityState {
        let daysUntil = Calendar.current.dateComponents([.day], from: .now, to: deadline).day ?? 0
        if daysUntil < 0 {
            return .completed
        } else if daysUntil <= 60 {
            return .inProgress
        } else {
            return .pending
        }
    }
}
