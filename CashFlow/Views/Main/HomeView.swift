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
        .navigationTitle("Dashboard")
        .background(Color(UIColor.systemGroupedBackground))
    }
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Ultime Operazioni")
                    .font(.headline)
                Spacer()
                NavigationLink(destination: TrophiesView()) {
                    Label("Obiettivi", systemImage: "trophy.fill")
                        .font(.caption.bold())
                        .foregroundColor(.yellow)
                        .padding(8)
                        .background(Color.yellow.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal)
            
            if viewModel.transactions.isEmpty {
                EmptyStateView()
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.transactions.prefix(5)) { tx in
                        TransactionRow(transaction: tx, viewModel: viewModel)
                        if tx.id != viewModel.transactions.prefix(5).last?.id {
                            Divider().padding(.leading, 70)
                        }
                    }
                }
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(12)
                .padding(.horizontal)
            }
        }
    }
}
