import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    @State private var selectedFilter: TimeFilter = .month
    @State private var selectedType: TransactionType = .expense
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                
                // 1. Selettore Temporale
                Picker("Periodo", selection: $selectedFilter) {
                    ForEach(TimeFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .onChange(of: selectedFilter) { _ in
                    viewModel.unlockTrophy(id: "analyst")
                }
                
                // 2. Riepilogo Finanziario (Cards + Bilancio)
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
                    
                    bilancioCard
                }
                .padding(.horizontal)
                
                // 3. Grafico a Torta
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
                    
                    chartSection
                }
                
                // 4. Lista Dettaglio Categorie
                categoryDetailList
            }
            .padding(.top)
        }
        .navigationTitle("Analisi")
        .background(Color(UIColor.systemGroupedBackground))
        .onAppear {
            viewModel.trackStatsView()
        }
    }
    
    // MARK: - Sotto-viste per pulizia codice
    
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
        .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2)
    }
    
    private var chartSection: some View {
        let chartData = viewModel.transactionsByCategory(for: selectedFilter, type: selectedType)
        return Group {
            if chartData.isEmpty {
                EmptyStateView() // Usiamo il componente centralizzato
            } else {
                Chart(chartData, id: \.category) { item in
                    SectorMark(angle: .value("Importo", item.total), angularInset: 1.5)
                        .cornerRadius(4)
                        .foregroundStyle(by: .value("Categoria", item.category.rawValue))
                }
                .frame(height: 240)
                .padding(.horizontal)
            }
        }
    }
    
    private var categoryDetailList: some View {
        let chartData = viewModel.transactionsByCategory(for: selectedFilter, type: selectedType)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(chartData, id: \.category) { item in
                HStack(spacing: 15) {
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
