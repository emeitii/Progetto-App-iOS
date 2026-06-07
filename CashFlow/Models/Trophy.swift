//
//  Trophy.swift
//  CashFlow
//
//  Scopo: Definisce la struttura dati di un singolo obiettivo (Trophy) e centralizza
//         il database statico (TrophyData) contenente tutti i trofei sbloccabili nell'app.
//  Tecnologie: Foundation, Identifiable (per le griglie/liste SwiftUI), Codable (per la persistenza).
//

import Foundation

/// Modello dati che rappresenta un singolo trofeo (obiettivo) all'interno del sistema di gamification.
/// Implementa `Identifiable` per permettere a SwiftUI di disporre i trofei in griglie o liste dinamiche,
/// e `Codable` per supportare l'eventuale codifica/decodifica del database.
struct Trophy: Identifiable, Codable {
    
    // MARK: - Proprietà del Modello
    
    /// Identificativo univoco del trofeo (es. "pioneer", "regular"). Coincide con la chiave usata nella logica di sblocco.
    let id: String
    
    /// Il titolo accattivante dell'obiettivo mostrato all'utente (es. "Pioniere", "Big Money").
    let title: String
    
    /// La spiegazione testuale dei requisiti necessari per sbloccare il trofeo.
    let description: String
    
    /// Il nome dell'icona SF Symbol associata visivamente al trofeo.
    let icon: String
    
    /// Il valore numerico obiettivo da raggiungere per considerare il trofeo completato (es. 100 per le transazioni).
    let targetValue: Int
}

// MARK: - Database Statico dei Trofei
/// Struttura contenitore che centralizza l'elenco ufficiale di tutti i trofei presenti nell'applicazione.
/// Utilizza una proprietà `static` (di classe) per rendere la lista accessibile ovunque senza dover istanziare la struttura.
struct TrophyData {
    
    /// Array statico contenente tutti gli obiettivi programmati all'interno di CashFlow.
    /// Questa lista funge da "singola fonte di verità" per popolare la schermata dei trofei.
    static let allTrophies: [Trophy] = [
        
        // Obiettivi legati all'inserimento e quantitativi delle transazioni
        Trophy(id: "pioneer", title: "Pioniere", description: "Inserisci la tua prima transazione", icon: "leaf.fill", targetValue: 1),
        Trophy(id: "regular", title: "Abitudinario", description: "Inserisci 100 transazioni", icon: "calendar.badge.clock", targetValue: 100),
        Trophy(id: "big_money", title: "Big Money", description: "Una transazione singola maggiore di 5000€", icon: "dollarsign.circle.fill", targetValue: 1),
        
        // Obiettivi legati all'interazione dell'utente con le feature di analisi
        Trophy(id: "visionary", title: "Visionario", description: "Controlla le statistiche 50 volte", icon: "eye.fill", targetValue: 50),
        Trophy(id: "analyst", title: "Analista", description: "Cambia il filtro temporale nelle statistiche 10 volte", icon: "chart.bar.fill", targetValue: 10),
        
        // Obiettivi legati alle azioni distruttive o di correzione
        Trophy(id: "error", title: "Errore", description: "Hai eliminato una transazione", icon: "trash.fill", targetValue: 1),
        
        // Obiettivi legati alla personalizzazione e alla sicurezza (Impostazioni)
        Trophy(id: "vault", title: "Cassaforte", description: "Attiva la protezione FaceID", icon: "lock.shield.fill", targetValue: 1),
        Trophy(id: "chameleon", title: "Camaleonte", description: "Cambia il tema dell'app", icon: "paintpalette.fill", targetValue: 1),
        Trophy(id: "postino", title: "Postino", description: "Attiva le notifiche", icon: "bell.badge.fill", targetValue: 1)
    ]
}
