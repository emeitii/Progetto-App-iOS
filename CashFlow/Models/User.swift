import Foundation

struct User: Codable {
    var nome: String
    var cognome: String
    var username: String
    var dataNascita: Date
    var email: String
    var password: String
}
