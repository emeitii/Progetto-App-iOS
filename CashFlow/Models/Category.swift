import SwiftUI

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
    
    // Aggiungiamo i colori per coerenza estetica nelle View
    var color: Color {
        switch self {
        case .salary: return .green
        case .bills: return .red
        case .food: return .orange
        case .transport: return .blue
        case .entertainment: return .pink
        case .shopping: return .purple
        case .health: return .red
        default: return .gray
        }
    }
}
