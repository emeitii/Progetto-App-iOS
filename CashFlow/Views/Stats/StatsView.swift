//
//  StatsView.swift
//  CashFlow
//
//  Scopo: Schermata analitica e centro di Business Intelligence dell'applicazione.
//         Aggrega i flussi di cassa storici e li rappresenta graficamente per categorie merceologiche
//         attraverso grafici macro-visivi (Swift Charts) e scomposizioni tabellari.
//  Tecnologie: SwiftUI (ScrollView, Segmented Picker), Swift Charts (SectorMark), Data Aggregation.
//

import SwiftUI
import Charts

/// Vista di analisi statistica dedicata alla scomposizione e visualizzazione dei trend di spesa e di entrata.
struct StatsView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Sorgente di verità globale per l'estrazione e il calcolo delle metriche aggregate.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - Local Filter States
    
    /// Filtro temporale applicato alle query di aggregazione (es. Mese, Anno, Tutto lo storico).
    @State private var selectedFilter: TimeFilter = .month
    
    /// Tipologia di flusso finanziario analizzato correntemente (.expense o .income).
    @State private var selectedType: TransactionType = .expense
    
    // MARK: - View Body
    var body: some View {
        VStack(spacing: 0) {
            
            // --- AREA FISSA (Top Sticky Header) ---
            /// Mantiene il selettore temporale fisso in alto durante lo scrolling dei grafici sottostanti.
            VStack(spacing: 15) {
                Picker("Periodo", selection: $selectedFilter) {
                    ForEach(TimeFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .padding(.top, 10)
                
                // MARK: - Gamification Trigger
                /// Intercetta il cambio di filtro e attiva in modo asincrono la verifica dell'obiettivo "Analista".
                .onChange(of: selectedFilter) { oldFilter, newFilter in
                    viewModel.unlockTrophy(id: "analyst")
                }
            }
            .padding(.bottom, 15)
            .background(Color(UIColor.systemGroupedBackground)) // Continuità cromatica senza stacchi visivi (Aesthetic)
            
            // --- AREA SCORREVOLE (Dynamic Content Dashboard) ---
            ScrollView {
                VStack(spacing: 25) {
                    
                    // 1. Modulo di Riepilogo Finanziario (KPI Cards)
                    VStack(spacing: 15) {
                        HStack(spacing: 15) {
                            SummaryMiniCard(
                                title: "Entrate \(selectedFilter.rawValue)",
                                value: viewModel.totalIncomes(for: selectedFilter),
                                color: .green,
                                viewModel: viewModel
                            )
                            SummaryMiniCard(
                                title: "Uscite \(selectedFilter.rawValue)",
                                value: viewModel.totalExpenses(for: selectedFilter),
                                color: .red,
                                viewModel: viewModel
                            )
                        }
                        
                        bilancioCard // Card estesa del saldo netto calcolato
                    }
                    .padding(.horizontal)
                    
                    // 2. Modulo di Data Visualization (Swift Charts)
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Composizione \(selectedType == .expense ? "Spese" : "Entrate")")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        Picker("Tipo", selection: $selectedType) {
                            Text("Uscite").tag(TransactionType.expense)
                            Text("Entrate").tag(TransactionType.income)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(.horizontal)
                        
                        chartSection // Sezione reattiva contenente il grafico a torta nativo
                    }
                    
                    // 3. Modulo di Scomposizione Tabellare Analitica
                    categoryDetailList
                }
                .padding(.top, 10)
            }
        }
        .navigationTitle("Analisi")
        .background(Color(UIColor.systemGroupedBackground))
        
        // MARK: - Analytics/Gamification Hook
        .onAppear {
            viewModel.trackStatsView() // Registra l'accesso alla schermata per sbloccare trofei legati alla costanza
        }
    }
}

// MARK: - View Extensions (Scomposizione Modulare delle Componenti)
extension StatsView {
    
    /// Card estesa focalizzata sul bilancio netto (Delta tra Entrate e Uscite del periodo).
    private var bilancioCard: some View {
        let net = viewModel.netBalance(for: selectedFilter)
        
        return VStack(alignment: .leading, spacing: 8) {
            Text("Bilancio \(selectedFilter.rawValue)")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)
            
            HStack {
                Text(viewModel.formatCurrency(net))
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(net >= 0 ? .green : .red)
                
                Spacer()
                
                // Iconografia semantica dinamica in base allo stato del bilancio
                Image(systemName: net >= 0 ? "arrow.up.right.circle.fill" : "arrow.down.right.circle.fill")
                    .font(.title)
                    .foregroundColor(net >= 0 ? .green : .red)
            }
            
            Text(net >= 0 ? "Ottimo! Stai risparmiando." : "Attenzione: sei in passivo.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2) // Ombra finissima (Aesthetic)
    }
    
    /// Area core di rendering grafico mediante Swift Charts.
    private var chartSection: some View {
        // Estrae il dataset aggregato pre-compilato dal ViewModel
        let chartData = viewModel.transactionsByCategory(for: selectedFilter, type: selectedType)
        
        return Group {
            if chartData.isEmpty {
                EmptyStateView() // Mostra il placeholder centralizzato se non sono presenti movimenti nel periodo
            } else {
                /// Genera un grafico a torta nativo sfruttando la scomposizione angolare declarativa.
                Chart(chartData, id: \.category) { item in
                    /// `SectorMark` mappa proporzionalmente il valore assoluto (`item.total`) in un angolo geometrico di cerchio.
                    SectorMark(angle: .value("Importo", item.total), angularInset: 1.5)
                        .cornerRadius(4) // Smussa gli angoli dei singoli spicchi della torta (Aesthetic)
                        /// Assegna una legenda e una codifica cromatica automatica differenziata basata sull'etichetta della categoria.
                        .foregroundStyle(by: .value("Categoria", item.category.rawValue))
                }
                .frame(height: 240)
                .padding(.horizontal)
            }
        }
    }
    
    /// Lista analitica discendente che mostra i dettagli numerici e le icone per ogni singola categoria presente nel grafico.
    private var categoryDetailList: some View {
        let chartData = viewModel.transactionsByCategory(for: selectedFilter, type: selectedType)
        
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(chartData, id: \.category) { item in
                HStack(spacing: 15) {
                    // Icona sferica stilizzata coerente con il brand book dell'app (Aesthetic)
                    ZStack {
                        Circle()
                            .fill(selectedType == .expense ? Color.red.opacity(0.1) : Color.green.opacity(0.1))
                            .frame(width: 35, height: 35)
                        Image(systemName: item.category.icon)
                            .foregroundColor(selectedType == .expense ? .red : .green)
                            .font(.system(size: 14))
                    }
                    
                    Text(item.category.rawValue)
                    
                    Spacer()
                    
                    Text(viewModel.formatCurrency(item.total))
                        .font(.body.bold())
                }
                .padding()
                
                // Inserisce una linea di divisione geometrica interrotta per preservare l'allineamento dell'icona
                if item.category != chartData.last?.category {
                    Divider().padding(.leading, 65)
                }
            }
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.bottom, 20)
    }
}
