/*
import Foundation
import SwiftUI

extension CashFlowViewModel {
    
    // MARK: - Proprietà Calcolate (Dashboard)
    var totalIncomesAllTime: Double {
        transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }
    
    var totalExpensesAllTime: Double {
        transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    var totalBalanceAllTime: Double {
        totalIncomesAllTime - totalExpensesAllTime
    }
    
    // MARK: - Gestione Transazioni
    func deleteTransaction(at offsets: IndexSet) {
        transactions.remove(atOffsets: offsets)
        unlockTrophy(id: "error")
    }
    
    func processRecurrentTransactions() {
        let now = Date()
        var newTransactions: [Transaction] = []
        
        for i in 0..<transactions.count {
            let tx = transactions[i]
            guard tx.recurrence != .none && !tx.isAutomated else { continue }
            
            var referenceDate = tx.lastGeneratedDate ?? tx.date
            while let nextDate = calculateNextDate(from: referenceDate, recurrence: tx.recurrence), nextDate <= now {
                let autoTx = Transaction(title: tx.title, amount: tx.amount, date: nextDate, type: tx.type, category: tx.category, note: "Ricorrenza automatica", recurrence: .none, isAutomated: true)
                newTransactions.append(autoTx)
                referenceDate = nextDate
                transactions[i].lastGeneratedDate = nextDate
            }
        }
        
        if !newTransactions.isEmpty {
            transactions.append(contentsOf: newTransactions)
            transactions.sort(by: { $0.date > $1.date })
            saveData()
        }
    }
    
    private func calculateNextDate(from date: Date, recurrence: Recurrence) -> Date? {
        let calendar = Calendar.current
        switch recurrence {
        case .daily: return calendar.date(byAdding: .day, value: 1, to: date)
        case .weekly: return calendar.date(byAdding: .day, value: 7, to: date)
        case .monthly: return calendar.date(byAdding: .month, value: 1, to: date)
        case .quarterly: return calendar.date(byAdding: .month, value: 3, to: date)
        case .semiannual: return calendar.date(byAdding: .month, value: 6, to: date)
        case .annual: return calendar.date(byAdding: .year, value: 1, to: date)
        case .none: return nil
        }
    }
    
    func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "it_IT")
        return formatter.string(from: NSNumber(value: value)) ?? "€ 0,00"
    }
}
*/
