//
//  TransactionType.swift
//  CashFlow
//
//  Scopo: Modello enumerativo (Enum) che definisce la natura binaria di una transazione,
//         dividendo i flussi in flussi in entrata (ricavi) e flussi in uscita (spese).
//  Tecnologie: Foundation, Codable (per consentire la serializzazione all'interno della struttura Transaction).
//

import Foundation

/// Enumerazione che stabilisce se un movimento finanziario è un'entrata o un'uscita.
/// Implementa `Codable` in modo da poter essere archiviato come proprietà nativa all'interno
/// della struttura `Transaction` salvata in UserDefaults.
enum TransactionType: String, Codable {
    
    // MARK: - Casi di Flusso Finanziario
    
    /// Rappresenta un afflusso di denaro (es. stipendio, regali, rimborsi).
    /// Nella UI, questo caso pilota i calcoli di addizione, il colore verde dei testi e il segno grafico "+".
    case income = "Entrata"
    
    /// Rappresenta un deflusso di denaro (es. bollette, shopping, alimentari).
    /// Nella UI, questo caso pilota i calcoli di sottrazione, il colore rosso dei testi e il segno grafico "-".
    case expense = "Uscita"
}
