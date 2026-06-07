//
//  TrophiesView.swift
//  CashFlow
//
//  Scopo: Schermata dedicata al sistema di fidelizzazione e gamification.
//         Mostra l'elenco completo degli obiettivi (trofei) disponibili nell'app,
//         calcolandone in tempo reale lo stato di sblocco, il valore incrementale
//         corrente e la percentuale di avanzamento grafico.
//  Tecnologie: SwiftUI (List, InsetGroupedListStyle, ForEach, Data-Driven UI rendering).
//

import SwiftUI

/// Vista di monitoraggio dei traguardi finanziari e degli obiettivi di risparmio sbloccati dall'utente.
struct TrophiesView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Connessione alla sorgente dati centralizzata. Fornisce le metriche aggregate necessarie
    /// a calcolare i progressi storici accumulati dall'utente rispetto ai target dei singoli trofei.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - View Body
    var body: some View {
        List {
            trophyListSection // Renderizza la collezione degli obiettivi di sistema
        }
        // MARK: - Navigation & Architectural Layout
        .navigationTitle("Trofei")
        
        /// Configura una barra di navigazione compatta (inline). Essendo una vista secondaria di dettaglio,
        /// questo stile ottimizza lo spazio verticale a disposizione dei contenuti informativi (Aesthetic).
        .navigationBarTitleDisplayMode(.inline)
        
        /// Applica il look nativo raggruppato e smussato di Apple (sfondo grigio a blocchi isolati),
        /// allineando l'interfaccia alle linee guida dell'interfaccia utente iOS (HIG).
        .listStyle(InsetGroupedListStyle())
    }
}

// MARK: - View Extensions (Scomposizione Modulare del Layout)
extension TrophiesView {
    
    /// Sezione logica dedicata alla mappatura dinamica e iterativa dei dati legati alla gamification.
    private var trophyListSection: some View {
        Section {
            /// Architettura Data-Driven: cicla il dataset immutabile statico `TrophyData.allTrophies`
            /// e instanzia in modo reattivo le righe grafiche necessarie.
            ForEach(TrophyData.allTrophies) { trophy in
                
                // MARK: - Real-time Progress Evaluation (Iniezione di Logica)
                /// Al passaggio di ogni record, la vista interroga il ViewModel per estrarre tre parametri chiave:
                /// 1. Il valore numerico assoluto raggiunto (es. 3 transazioni registrate su 10).
                /// 2. La normalizzazione in percentuale (es. 0.30 per la barra di progresso).
                /// 3. Lo stato booleano di verifica del completamento del traguardo.
                TrophyRow(
                    trophy: trophy,
                    currentValue: viewModel.currentProgressValue(for: trophy.id),
                    progress: viewModel.progressPercentage(for: trophy),
                    isUnlocked: viewModel.unlockedTrophyIDs.contains(trophy.id)
                )
                // Padding di respiro personalizzato per equilibrare la densità visiva della cella (Aesthetic)
                .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
            }
        } header: {
            Text("Obiettivi e Missioni")
        } footer: {
            Text("Completa le missioni per sbloccare tutti i trofei!")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
    }
}
