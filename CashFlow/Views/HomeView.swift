import SwiftUI

struct HomeView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    var body: some View {
        // Estrazione dati corretta dal ViewModel
        let balance = viewModel.totalBalanceAllTime
        let incomes = viewModel.totalIncomesAllTime
        let expenses = viewModel.totalExpensesAllTime
        
        ScrollView {
            VStack(spacing: 24) {
                
                // 1. Header Saldo Principale
                VStack(spacing: 8) {
                    Text("Saldo Totale")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(viewModel.formatCurrency(balance))
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                }
                .padding(.top, 30)
                
                // 2. Riepilogo Entrate/Uscite (Cards)
                HStack(spacing: 16) {
                    SummaryCard(title: "Entrate", value: incomes, color: .green, vm: viewModel)
                    SummaryCard(title: "Uscite", value: expenses, color: .red, vm: viewModel)
                }
                .padding(.horizontal)
                
                // 3. Lista Transazioni Recenti
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Text("Ultime Operazioni")
                            .font(.headline)
                        
                        Spacer()
                        
                        // Pulsante per andare ai Trofei
                        NavigationLink(destination: TrophiesView()) {
                            HStack(spacing: 4) {
                                Image(systemName: "trophy.fill")
                                Text("Obiettivi")
                            }
                            .font(.caption.bold())
                            .foregroundColor(.yellow)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.yellow.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal)
                    
                    if viewModel.transactions.isEmpty {
                        EmptyStateView()
                    } else {
                        // Mostriamo le ultime 5 operazioni registrate
                        ForEach(viewModel.transactions.prefix(5)) { tx in
                            TransactionRow(transaction: tx, vm: viewModel)
                        }
                    }
                }
            }
        }
        .navigationTitle("Dashboard")
        .background(Color(UIColor.systemGroupedBackground))
    }
}

// MARK: - Componenti di Supporto

struct SummaryCard: View {
    let title: String
    let value: Double
    let color: Color
    let vm: CashFlowViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.caption2)
                .bold()
                .foregroundColor(.secondary)
            Text(vm.formatCurrency(value))
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    let vm: CashFlowViewModel
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "it_IT")
        return formatter
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(transaction.type == .income ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: transaction.category.icon)
                    .foregroundColor(transaction.type == .income ? .green : .red)
                    .font(.system(size: 18))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.title)
                    .font(.body)
                    .bold()
                    .lineLimit(1)
                
                Text(dateFormatter.string(from: transaction.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(vm.formatCurrency(transaction.amount))
                    .font(.body)
                    .bold()
                    .foregroundColor(transaction.type == .income ? .green : .primary)
                
                HStack(spacing: 4) {
                    if transaction.recurrence != .none {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 8))
                            .foregroundColor(.blue)
                        Text(transaction.recurrence.rawValue)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.blue)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(4)
                    }
                    
                    Text(transaction.category.rawValue)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text("Nessuna operazione registrata")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
