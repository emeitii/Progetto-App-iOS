//
//  Recurrence.swift
//  CashFlow
//
//  Scopo: Modello enumerativo (Enum) che definisce i intervalli di ricorrenza temporale
//         disponibili per le transazioni automatizzate (es. abbonamenti, stipendi fisser, affitti).
//  Tecnologie: Foundation, Codable (per il salvataggio in JSON), CaseIterable (per popolare i selettori della UI).
//

import Foundation

/// Enumerazione dei tipi di ricorrenza supportati dall'applicazione.
/// Associa a ogni caso una stringa in lingua italiana che viene mostrata direttamente all'utente nell'interfaccia.
/// Implementa `Codable` per consentire la serializzazione nei database locali e `CaseIterable` per generare automaticamente
/// la lista delle opzioni all'interno dei menu a tendina (Picker) nella vista di inserimento movimento.
enum Recurrence: String, Codable, CaseIterable {
    
    // MARK: - Casi di Ricorrenze Temporali
    
    /// Nessuna ripetizione. La transazione è considerata un evento singolo e isolato.
    case none = "Nessuna"
    
    /// Ripetizione ogni giorno. Utile per tracciare micro-spese quotidiane o budget giornalieri.
    case daily = "Giornaliera"
    
    /// Ripetizione ogni 7 giorni. Adatta per entrate/uscite a cadenza settimanale.
    case weekly = "Settimanale"
    
    /// Ripetizione mensile. Il caso d'uso più comune per stipendi, affitti o abbonamenti standard (Netflix, Spotify, ecc.).
    case monthly = "Mensile"
    
    /// Ripetizione ogni 3 mesi. Tipica di alcune bollette energetiche o scadenze di tasse.
    case quarterly = "Trimestrale"
    
    /// Ripetizione ogni 6 mesi. Utilizzata per pagamenti o entrate a frequenza semestrale.
    case semiannual = "Semestrale"
    
    /// Ripetizione ogni 12 mesi. Ideale per abbonamenti annuali, assicurazioni auto o tasse ricorrenti a lungo termine.
    case annual = "Annuale"
}
