//
//  Category.swift
//  CashFlow
//
//  Scopo: Modello enumerativo (Enum) che definisce le categorie di spesa e ricavo dell'app.
//         Associa a ciascuna categoria un nome leggibile, un'icona di sistema e un colore.
//  Tecnologie: SwiftUI, Codable (per la serializzazione JSON), CaseIterable (per ciclare le categorie nelle View).
//

import SwiftUI

/// Enumerazione delle categorie disponibili nell'applicazione.
/// Implementa `Codable` per essere salvata in UserDefaults, `CaseIterable` per popolare i menu a tendina (Picker),
/// e `Identifiable` per l'integrazione nativa nei cicli `ForEach` di SwiftUI.
enum Category: String, Codable, CaseIterable, Identifiable {
    
    // MARK: - Casi dell'Enumerazione (Casi d'Uso)
    case shopping = "Shopping"
    case food = "Alimentari"
    case transport = "Trasporti"
    case bills = "Bollette"
    case entertainment = "Svago"
    case health = "Salute"
    case salary = "Stipendio"
    case gifts = "Regali"
    case general = "Generale"
    
    // MARK: - Protocollo Identifiable
    /// Fornisce un identificativo univoco per ogni caso, richiesto da SwiftUI per gestire le liste in modo efficiente.
    var id: String { self.rawValue }
    
    // MARK: - Proprietà Computate (Interfaccia Visiva)
    
    /// Restituisce il nome dell'icona SF Symbol associata alla categoria.
    /// Utilizzata per mantenere un'interfaccia visiva coerente ed espressiva in tutte le liste e nei grafici.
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
    
    /// Restituisce il colore identificativo della categoria.
    /// Essenziale per la coerenza estetica (Aesthetic) dell'applicazione, in particolare per la differenziazione
    /// cromatica all'interno dei grafici statistici (Pie Chart / Bar Chart) e dei badge.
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
