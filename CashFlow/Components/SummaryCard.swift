//
//  SummaryCard.swift
//  CashFlow
//
//  Scopo: Componente grafico riutilizzabile (Custom View Card) progettato per visualizzare
//         i riassunti finanziari (Entrate totali, Uscite totali o Bilancio Netto) nella Dashboard.
//  Tecnologie: SwiftUI (VStack, Text, Modificatori di background e shadow).
//

import SwiftUI

/// Una scheda informativa (Card) con layout verticale ed estetica moderna.
/// Ottimizzata per esporre in modo chiaro un titolo categorico e un rispettivo valore monetario formattato.
struct SummaryCard: View {
    
    // MARK: - Properties (Dipendenze di Input)
    
    /// Il titolo della scheda, visualizzato in alto (es. "Entrate", "Uscite", "Bilancio").
    let title: String
    
    /// Il valore numerico grezzo da mostrare all'interno della card.
    let value: Double
    
    /// Il colore tipografico da applicare alla cifra monetaria (es. verde per entrate, rosso per uscite).
    let color: Color
    
    /// Istanza del ViewModel iniettata per delegare la formattazione della valuta standardizzata.
    let viewModel: CashFlowViewModel
    
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading, spacing: 4) { // Allineamento a sinistra con spaziatura compatta
            
            // 1. Etichetta del Titolo (Metadato)
            Text(title.uppercased()) // Forzato in maiuscolo per uno stile editoriale e pulito
                .font(.caption2) // Dimensioni ridotte, tipiche dei sotto-titoli di sistema Apple
                .bold() // Testo in grassetto per aumentarne la leggibilità
                .foregroundColor(.secondary) // Colore grigio attenuato per dare gerarchia visiva
            
            // 2. Valore Monetario Formattato
            /// Richiama la funzione di utility del ViewModel per convertire il `Double` in una stringa localizzata (es. € 1.250,00).
            Text(viewModel.formatCurrency(value))
                .font(.system(.headline, design: .rounded)) // Font di sistema con design arrotondato (Aesthetic)
                .foregroundColor(color) // Colore dinamico guidato dal contesto finanziario
        }
        // MARK: - Modificatori di Layout, Contenitore ed Estetica (UX/UI)
        
        /// Estende la card orizzontalmente in modo da distribuire equamente lo spazio se affiancata ad altre card (es. in una HGrid o HStack).
        .frame(maxWidth: .infinity, alignment: .leading)
        
        /// Spaziatura interna (padding) per distanziare il testo dai bordi fisici della card.
        .padding()
        
        /// Sfondo adattivo nativo di iOS. Cambia automaticamente tonalità tra Light Mode e Dark Mode
        /// per garantire il massimo contrasto rispetto allo sfondo della schermata principale.
        .background(Color(UIColor.secondarySystemGroupedBackground))
        
        /// Arrotondamento degli angoli del background per conferire un look moderno e morbido (Card Design).
        .cornerRadius(12)
        
        /// Micro-ombra sfumata per dare profondità tridimensionale (effetto elevazione) senza appesantire la UI.
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
