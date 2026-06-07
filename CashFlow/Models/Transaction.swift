import Foundation

struct Transaction: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var amount: Double
    var date: Date
    var type: TransactionType
    var category: Category
    var recurrence: Recurrence
    var isAutomated: Bool
    var lastGeneratedDate: Date?
}
