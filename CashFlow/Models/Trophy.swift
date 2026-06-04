import Foundation

struct Trophy: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let targetValue: Int
}

struct TrophyData {
    static let allTrophies: [Trophy] = [
        Trophy(id: "pioneer", title: "Pioniere", description: "Inserisci la tua prima transazione", icon: "leaf.fill", targetValue: 1),
        Trophy(id: "regular", title: "Abitudinario", description: "Inserisci 100 transazioni", icon: "calendar.badge.clock", targetValue: 100),
        Trophy(id: "big_money", title: "Big Money", description: "Una transazione singola maggiore di 5000€", icon: "dollarsign.circle.fill", targetValue: 1),
        Trophy(id: "visionary", title: "Visionario", description: "Controlla le statistiche 50 volte", icon: "eye.fill", targetValue: 50),
        Trophy(id: "error", title: "Errore", description: "Hai eliminato una transazione", icon: "trash.fill", targetValue: 1),
        Trophy(id: "analyst", title: "Analista", description: "Cambia il filtro temporale nelle statistiche 10 volte", icon: "chart.bar.fill", targetValue: 10),
        Trophy(id: "vault", title: "Cassaforte", description: "Attiva la protezione FaceID", icon: "lock.shield.fill", targetValue: 1),
        Trophy(id: "chameleon", title: "Camaleonte", description: "Cambia il tema dell'app", icon: "paintpalette.fill", targetValue: 1),
        Trophy(id: "postino", title: "Postino", description: "Attiva le notifiche", icon: "bell.badge.fill", targetValue: 1)
    ]
}
