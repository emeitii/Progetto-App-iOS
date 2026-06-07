//
//  TimeFilter.swift
//  CashFlow
//
//  Scopo: Modello enumerativo (Enum) utilizzato per gestire i filtri temporali
//         all'interno della Dashboard e delle schermate di analisi statistica.
//  Tecnologie: Foundation, CaseIterable (per generare automaticamente i segmenti della UI).
//

import Foundation

/// Enumerazione che definisce gli intervalli di tempo per il filtraggio delle transazioni.
/// Implementa `CaseIterable` per consentire a SwiftUI di ciclare tra i vari filtri e popolare
/// automaticamente i componenti di selezione della UI (come i `Picker` in stile `SegmentedPickerStyle`).
enum TimeFilter: String, CaseIterable {
    
    // MARK: - Filtri Temporali (Scenari di Analisi)
    
    /// Isola e mostra esclusivamente i movimenti finanziari avvenuti nella settimana corrente.
    /// Ideale per il monitoraggio delle spese quotidiane a brevissimo termine.
    case week = "Settimana"
    
    /// Isola e mostra i movimenti avvenuti nel mese solare in corso.
    /// È il filtro standard e più rilevante per confrontare le spese con lo stipendio mensile.
    case month = "Mese"
    
    /// Filtra i dati aggregando tutte le transazioni dell'anno solare corrente.
    /// Ottimo per valutare l'andamento del risparmio e la pianificazione fiscale a lungo termine.
    case year = "Anno"
    
    /// Rimuove qualsiasi restrizione temporale, mostrando il bilancio storico complessivo (All-Time).
    /// Rappresenta il patrimonio netto totale accumulato dall'inizio dell'uso dell'applicazione.
    case all = "Generale"
}
