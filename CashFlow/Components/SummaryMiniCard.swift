//
//  SummaryMiniCard.swift
//  CashFlow
//
//  Scopo: Componente grafico riutilizzabile in formato ridotto (Mini Card View).
//         Progettato per visualizzare metriche e riassunti finanziari secondari
//         all'interno di layout densi di informazioni o griglie multi-colonna (LazyHGrid/LazyVGrid).
//  Tecnologie: SwiftUI (VStack, Text, Modificatori adattivi e micro-ombreggiature).
//

import SwiftUI

/// Una versione miniaturizzata e ottimizzata della scheda di riepilogo finanziario.
/// Mantiene intatta la struttura logica della card principale riducendo il peso visivo, i font e l'impatto dell'ombra.
struct SummaryMiniCard: View {
    
    // MARK: - Properties (Input Parameters)
    
    /// Il titolo della mini card (es. "Oggi", "Media"). Viene visualizzato con il case originale (senza forzatura uppercase).
    let title: String
    
    /// L'importo monetario numerico associato alla metrica.
    let value: Double
    
    /// Il colore tipografico da applicare al valore monetario per indicarne lo stato (es. verde, rosso, grigio).
    let color: Color
    
    /// Riferimento al ViewModel per delegare la formattazione localizzata dei numeri in stringhe di valuta (€).
    let viewModel: CashFlowViewModel
    
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading, spacing: 4) { // Layout verticale compatto ad allineamento sinistro
            
            // 1. Titolo della Metrica Secondaria
            Text(title)
                .font(.system(size: 11, weight: .medium)) // Font di dimensione fissa e controllata per layout grigliati
                .foregroundColor(.secondary) // Colore di sistema opaco per mantenere la gerarchia visiva
            
            // 2. Valore Monetario Compresso
            Text(viewModel.formatCurrency(value))
                .font(.system(size: 17, weight: .bold, design: .rounded)) // Font arrotondato prominente (17pt) ma più piccolo della card standard
                .foregroundColor(color) // Colore semantico contestuale
        }
        // MARK: - Layout & Micro-Styling Modifiers (Aesthetic)
        
        /// Occupa tutto lo spazio orizzontale allocato dal contenitore genitore (es. una cella di una griglia).
        .frame(maxWidth: .infinity, alignment: .leading)
        
        /// Margine interno uniforme per separare i testi dal confine fisico della mini card.
        .padding()
        
        /// Sfondo adattivo nativo di iOS. Garantisce un look elegante sia in Light che in Dark Mode
        /// integrandosi fluidamente con le superfici dei contenitori raggruppati di sistema.
        .background(Color(UIColor.secondarySystemGroupedBackground))
        
        /// Raggio di curvatura degli angoli (12pt). Identico a quello della card principale
        /// per preservare la coerenza geometrica e l'identità visiva del brand (Brand Continuity).
        .cornerRadius(12)
        
        /// Micro-ombra quasi impercettibile (opacità ridotta al 2%). Evita che in layout densi o con molte card affiancate
        /// lo schermo risulti visivamente pesante o caotico, mantenendo l'interfaccia estremamente pulita e "flat".
        .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2)
    }
}
