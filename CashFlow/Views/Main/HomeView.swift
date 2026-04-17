import SwiftUI

struct HomeView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // Proprietà di supporto per "estrarre" i dati in modo sicuro
    private var balance: Double {
        return viewModel.totalBalanceAllTime
    }
    
    private var incomes: Double {
        return viewModel.totalIncomesAllTime
    }
    
    private var expenses: Double {
        return viewModel.totalExpensesAllTime
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // 1. Header Saldo
                VStack(spacing: 8) {
                    Text("Saldo Totale")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(viewModel.formatCurrency(self.balance))
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                }
                .padding(.top, 30)
                
                // 2. Cards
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
                .padding(.horizontal)
                
                recentTransactionsSection
            }
        }
        .navigationTitle("Home")
        .scrollDisabled(true)
        .background(Color(UIColor.systemGroupedBackground))
    }
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Ultime Operazioni")
                .font(.headline)
                .padding(.horizontal)
            
            if viewModel.transactions.isEmpty {
                EmptyStateView()
            } else {
                // Usiamo una VStack con spacing per distanziare le card
                VStack(spacing: 12) {
                    ForEach(viewModel.transactions.prefix(4)) { tx in
                        TransactionRow(transaction: tx, viewModel: viewModel)
                            // Ogni riga diventa una card indipendente
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                            // Ombra leggera per dare profondità (opzionale, per l'aesthetic)
                            .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
