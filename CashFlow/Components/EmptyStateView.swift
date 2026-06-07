//
//  EmptyStateView.swift
//  CashFlow
//
//  Scopo: Componente grafico riutilizzabile (Custom View) mostrato a schermo quando
//         la lista delle transazioni è vuota (es. al primo avvio dell'app o applicando filtri restrittivi).
//  Tecnologie: SwiftUI (VStack, Image, Text).
//

import SwiftUI

/// Vista di cortesia che informa l'utente dell'assenza di dati da mostrare.
/// Evita l'effetto "schermata bianca desolata", migliorando l'esperienza utente (UX) complessiva.
struct EmptyStateView: View {
    
    // MARK: - View Body
    var body: some View {
        VStack(spacing: 12) { // Distanza verticale uniforme tra l'icona e il testo
            
            // 1. Icona descrittiva dello stato vuoto
            Image(systemName: "tray")
                .font(.largeTitle) // Icona prominente di grandi dimensioni
                .foregroundColor(.secondary) // Colore grigio neutro di sistema per un look minimale
            
            // 2. Testo di feedback per l'utente
            Text("Nessuna operazione registrata")
                .font(.subheadline) // Stile tipografico secondario, non invasivo
                .foregroundColor(.secondary) // Coerenza cromatica con l'icona sopra
        }
        // MARK: - Modificatori di Layout & Estetica
        
        /// Espande la vista in orizzontale occupando tutto lo spazio disponibile.
        /// Questo permette di centrare perfettamente il componente all'interno della schermata madre.
        .frame(maxWidth: .infinity)
        
        /// Aggiunge un margine verticale interno (padding) per distanziare l'Empty State
        /// dagli altri elementi grafici della pagina (come grafici o intestazioni).
        .padding(.vertical, 40)
    }
}
