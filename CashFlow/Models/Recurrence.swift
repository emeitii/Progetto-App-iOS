import Foundation

enum Recurrence: String, Codable, CaseIterable {
    case none = "Nessuna"
    case daily = "Giornaliera"
    case weekly = "Settimanale"
    case monthly = "Mensile"
    case quarterly = "Trimestrale"
    case semiannual = "Semestrale"
    case annual = "Annuale"
}
