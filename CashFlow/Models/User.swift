import Foundation

struct User: Codable {
    var nome: String
    var cognome: String
    var username: String
    var dataNascita: Date
    var email: String
    var password: String
    var notificationsEnabled: Bool = false
    
    // Comodo per mostrare "Matteo Santarelli" nelle View
    var displayName: String {
        return "\(nome) \(cognome)"
    }
}
