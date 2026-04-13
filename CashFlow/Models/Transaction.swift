import Foundation
import SwiftUI

// MARK: - Enums
enum TransactionType: String, Codable {
    case income = "Entrata"
    case expense = "Uscita"
}

enum Category: String, Codable, CaseIterable, Identifiable {
    case shopping = "Shopping"
    case food = "Alimentari"
    case transport = "Trasporti"
    case bills = "Bollette"
    case entertainment = "Svago"
    case health = "Salute"
    case salary = "Stipendio"
    case gifts = "Regali"
    case general = "Generale"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .shopping: return "cart.fill"
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .bills: return "doc.text.fill"
        case .entertainment: return "gamecontroller.fill"
        case .health: return "heart.fill"
        case .salary: return "banknote.fill"
        case .gifts: return "gift.fill"
        case .general: return "ellipsis.circle.fill"
        }
    }
}

enum Recurrence: String, Codable, CaseIterable {
    case none = "Nessuna"
    case daily = "Giornaliera"
    case weekly = "Settimanale"
    case monthly = "Mensile"
    case quarterly = "Trimestrale"
    case semiannual = "Semestrale"
    case annual = "Annuale"
}

// MARK: - Transaction Model
struct Transaction: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var amount: Double
    var date: Date
    var type: TransactionType
    var category: Category
    var subCategory: String?
    var note: String?
    var recurrence: Recurrence
    var isAutomated: Bool
    var lastGeneratedDate: Date?
}

import Foundation

enum TimeFilter: String, CaseIterable {
    case week = "Settimana"
    case month = "Mese"
    case year = "Anno"
    case all = "Tutto"
}
