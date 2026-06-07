//
//  HomeView.swift
//  CashFlow
//
//  Scopo: Schermata principale dell'applicazione (Dashboard / Home).
//         Funge da hub informativo centrale, mostrando il bilancio complessivo (saldo globale),
//         il riepilogo rapido delle entrate/uscite e lo storico abbreviato degli ultimi movimenti.
//  Tecnologie: SwiftUI (ScrollView, ForEach, EnvironmentObject, proprietà computate protette).
//

import SwiftUI

/// Vista principale deputata alla visualizzazione dello stato economico riassuntivo dell'utente.
struct HomeView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Connessione reattiva alla sorgente dati centralizzata. Qualsiasi mutazione nel database locale
    /// (es. aggiunta o cancellazione di una transazione) aggiornerà istantaneamente i valori di questa schermata.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - Safe Data Extraction (Proprietà Computate Private)
    /// Queste proprietà estraggono in sicurezza i dati numerici dal ViewModel, isolando la logica della vista
    /// ed evitando calcoli ridondanti o accessi diretti non protetti all'ambiente durante i cicli di rendering.
    
    /// Calcola il saldo netto cumulativo (Entrate - Uscite storiche).
    private var balance: Double {
        return viewModel.totalBalanceAllTime
    }
    
    /// Estrae il volume totale lordo delle transazioni in attivo.
    private var incomes: Double {
        return viewModel.totalIncomesAllTime
    }
    
    /// Estrae il volume totale lordo dei deflussi di spesa.
    private var expenses: Double {
        return viewModel.totalExpensesAllTime
    }

    // MARK: - View Body
    var body: some View {
        ScrollView {
            VStack(spacing: 24) { // Spaziatura verticale standardizzata per dare respiro ai moduli (Aesthetic)
                
                // 1. HEADER SALDO (Hero Component)
                /// Posizionato in cima alla gerarchia visiva. Sfrutta una dimensione tipografica importante (42pt)
                /// e un font arrotondato per catturare immediatamente l'attenzione del fruitore sul dato più importante.
                VStack(spacing: 8) {
                    Text("Saldo Totale")
                        .font(.subheadline)
                        .foregroundColor(.secondary) // Tonalità attenuata per non competere con la cifra numerica
                    
                    Text(viewModel.formatCurrency(self.balance))
                        .font(.system(size: 42, weight: .bold, design: .rounded)) // Look moderno e smussato
                }
                .padding(.top, 30) // Margine extra per staccare il testo dal Navigation Header
                
                // 2. SUMMARY CARDS ROW (Modulo orizzontale simmetrico)
                /// Affianca due istanze del componente atomico `SummaryCard` ripartendo equamente lo spazio
                /// grazie al comportamento interno flessibile delle card (`maxWidth: .infinity`).
                HStack(spacing: 16) {
                    SummaryCard(
                        title: "Entrate",
                        value: self.incomes,
                        color: .green,
                        viewModel: viewModel
                    )
                    
                    SummaryCard(
                        title: "Uscite",
                        value: self.expenses,
                        color: .red,
                        viewModel: viewModel
                    )
                }
                .padding(.horizontal) // Allinea il modulo ai margini laterali sicuri dello schermo
                
                // 3. RECENT TRANSACTIONS SECTION (Elenco cronologico asincrono)
                recentTransactionsSection
            }
        }
        // MARK: - Schermata Modifiers (Global Styling)
        .navigationTitle("Home")
        
        /// Blocca lo scroll nativo della ScrollView. Mantiene l'interfaccia fissa e stabile su layout standard,
        /// delegando l'eventuale elasticità verticale esclusivamente se i contenuti eccedono lo schermo,
        /// preservando l'eleganza estetica (Aesthetic) voluta nel Design Spec.
        .scrollDisabled(true)
        
        /// Colore di sfondo grigio chiaro di sistema. Crea contrasto con le card bianche sovrapposte,
        /// garantendo l'effetto "materiale fluttuante tridimensionale" tipico di iOS.
        .background(Color(UIColor.systemGroupedBackground))
    }
    
    // MARK: - Subviews (Code Decomposition)
    
    /// Sotto-sezione dedicata alla visualizzazione selettiva degli ultimi movimenti immessi.
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            // Intestazione della sezione storica
            Text("Ultime Operazioni")
                .font(.headline)
                .padding(.horizontal)
            
            // Gestione condizionale del flusso (UX Fail-Safe)
            if viewModel.transactions.isEmpty {
                // Se l'utente non ha transazioni, mostra una vista illustrativa segnaposto pulita
                EmptyStateView()
            } else {
                // Se sono presenti dati, isola e renderizza esclusivamente le ultime 4 transazioni registrate
                VStack(spacing: 12) {
                    /// `.prefix(4)` ottimizza drasticamente le performance: evita di caricare l'intero
                    /// array in memoria, estraendo solo i primi 4 record (i più recenti) per scopi di anteprima.
                    ForEach(viewModel.transactions.prefix(4)) { tx in
                        TransactionRow(transaction: tx, viewModel: viewModel)
                            // Incapsulamento indipendente di ogni cella per standardizzare il design
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                            // Micro-ombra coordinata con l'opacità minima dell'ecosistema CashFlow
                            .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
