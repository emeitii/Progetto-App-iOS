//
//  Transaction.swift
//  CashFlow
//
//  Scopo: Struttura dati (Struct) fondamentale che rappresenta un singolo movimento
//         finanziario (sia esso un'entrata o un'uscita) all'interno dell'applicazione.
//  Tecnologie: Foundation, Identifiable (per le liste SwiftUI), Codable (per la persistenza JSON).
//

import Foundation

/// Rappresentazione di una transazione finanziaria.
/// Implementa `Identifiable` per consentire a SwiftUI di tracciare in modo univoco ogni riga nelle liste (`List`/`ForEach`)
/// e `Codable` per permettere la conversione automatica in formato JSON per il salvataggio in `UserDefaults`.
struct Transaction: Identifiable, Codable {
    
    // MARK: - Proprietà Identificative
    
    /// Identificativo univoco generato automaticamente tramite UUID (Universally Unique Identifier).
    /// Garantisce che anche due transazioni identiche (stesso titolo, importo e data) siano trattate come oggetti distinti.
    var id: UUID = UUID()
    
    // MARK: - Informazioni Base del Movimento
    
    /// Il nome o la descrizione del movimento inserito dall'utente (es. "Spesa Esselunga", "Stipendio").
    var title: String
    
    /// Il valore monetario del movimento. Viene memorizzato come valore positivo (Double);
    /// il segno grafico (+ o -) viene stabilito dinamicamente nella UI in base al `type`.
    var amount: Double
    
    /// La data e l'ora in cui è stata effettuata o pianificata la transazione.
    var date: Date
    
    // MARK: - Proprietà Tipizzate (Enum Relativi)
    
    /// Specifica la natura del movimento: se si tratta di un afflusso (`.income`) o di un deflusso (`.expense`).
    var type: TransactionType
    
    /// La categoria merceologica associata (es. `.food`, `.shopping`, `.bills`), utile per la classificazione e i grafici.
    var category: Category
    
    // MARK: - Logica di Automazione e Ricorrenza
    
    /// Indica l'intervallo di ripetizione automatica selezionato per questo specifico movimento (es. `.monthly`).
    var recurrence: Recurrence
    
    /// Flag booleano di controllo del sistema.
    /// Impostato su `true` se la transazione è stata generata automaticamente dall'algoritmo in background;
    /// impostato su `false` se è la transazione "madre" originale o se è stata creata manualmente dall'utente.
    var isAutomated: Bool
    
    /// Traccia la data dell'ultimo duplicato automatico generato a partire da questa transazione ricorrente.
    /// Essenziale per evitare che l'algoritmo duplichi all'infinito o crei transazioni doppie per lo stesso periodo.
    var lastGeneratedDate: Date?
}
