import Foundation
import SwiftUI
import Combine
import LocalAuthentication
import UserNotifications // NECESSARIO per gestire i permessi

@MainActor
class CashFlowViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var transactions: [Transaction] = [] { didSet { saveData(); checkTransactionTrophies() } }
    @Published var currentUser: User? { didSet { saveUser() } }
    @Published var isAuthenticated: Bool = false
    @Published var unlockedTrophyIDs: Set<String> = []
    
    // MARK: - AppStorage (Settings & Stats)
    @AppStorage("statsViewsCount") var statsViewsCount: Int = 0
    @AppStorage("isRegistered") var isRegistered: Bool = false
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false
    @AppStorage("useFaceID") var useFaceID: Bool = false { didSet { if useFaceID { unlockTrophy(id: "vault") } } }
    @AppStorage("appTheme") var appTheme: Int = 0 { didSet { unlockTrophy(id: "chameleon") } }
    
    // MARK: - Constants
    private let txKey = "SavedTransactions"
    private let userKey = "SavedUser"
    private let trophyKey = "SavedTrophies"
    
    // MARK: - Initialization
    init() {
        loadData()
        processRecurrentTransactions()
    }
}

// MARK: - Gestione Transazioni & Ricorrenze
extension CashFlowViewModel {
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
}

// MARK: - Calcoli Dashboard & Filtri
extension CashFlowViewModel {
    func filteredTransactions(for filter: TimeFilter) -> [Transaction] {
        let calendar = Calendar.current
        let now = Date()
        return transactions.filter { tx in
            switch filter {
            case .week: return calendar.isDate(tx.date, equalTo: now, toGranularity: .weekOfYear)
            case .month: return calendar.isDate(tx.date, equalTo: now, toGranularity: .month)
            case .year: return calendar.isDate(tx.date, equalTo: now, toGranularity: .year)
            case .all: return true
            }
        }
    }

    func totalIncomes(for filter: TimeFilter) -> Double {
        filteredTransactions(for: filter).filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }

    func totalExpenses(for filter: TimeFilter) -> Double {
        filteredTransactions(for: filter).filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }

    func netBalance(for filter: TimeFilter) -> Double {
        totalIncomes(for: filter) - totalExpenses(for: filter)
    }

    func transactionsByCategory(for filter: TimeFilter, type: TransactionType) -> [(category: Category, total: Double)] {
        let filtered = filteredTransactions(for: filter).filter { $0.type == type }
        let grouped = Dictionary(grouping: filtered) { $0.category }
        return grouped.map { (category: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.total > $1.total }
    }
    
    func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "it_IT")
        return formatter.string(from: NSNumber(value: value)) ?? "€ 0,00"
    }
}

// MARK: - Sistema Trofei & Notifiche
extension CashFlowViewModel {
    
    // NUOVA FUNZIONE: Richiesta Notifiche + Trofeo Postino
    func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted {
                Task { @MainActor in
                    self.notificationsEnabled = true
                    self.unlockTrophy(id: "postino")
                }
            }
        }
    }

    func unlockTrophy(id: String) {
        if !unlockedTrophyIDs.contains(id) {
            unlockedTrophyIDs.insert(id)
            saveTrophies()
            // Haptic Feedback per lo sblocco
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
    
    func trackStatsView() {
        statsViewsCount += 1
        if statsViewsCount >= 50 { unlockTrophy(id: "visionary") }
    }
    
    private func checkTransactionTrophies() {
        guard !transactions.isEmpty else { return }
        unlockTrophy(id: "pioneer")
        if transactions.count >= 100 { unlockTrophy(id: "regular") }
        if transactions.contains(where: { $0.amount >= 5000 }) { unlockTrophy(id: "big_money") }
        
        let recurrentCount = transactions.filter { $0.recurrence != .none && !$0.isAutomated }.count
        if recurrentCount >= 3 { unlockTrophy(id: "swiss_watch") }
        if transactions.contains(where: { $0.date > Date() }) { unlockTrophy(id: "predictor") }
    }
    
    func currentProgressValue(for trophyID: String) -> Int {
        switch trophyID {
        case "pioneer": return transactions.isEmpty ? 0 : 1
        case "regular": return transactions.count
        case "big_money": return transactions.contains(where: { $0.amount >= 5000 }) ? 1 : 0
        case "visionary": return statsViewsCount
        case "vault": return useFaceID ? 1 : 0
        case "chameleon": return appTheme != 0 ? 1 : 0
        case "postino": return notificationsEnabled ? 1 : 0 // Controllo per il nuovo trofeo
        case "swiss_watch": return transactions.filter { $0.recurrence != .none && !$0.isAutomated }.count
        case "predictor": return transactions.contains(where: { $0.date > Date() }) ? 1 : 0
        default: return unlockedTrophyIDs.contains(trophyID) ? 1 : 0
        }
    }

    func progressPercentage(for trophy: Trophy) -> Double {
        let current = Double(currentProgressValue(for: trophy.id))
        return min(current / Double(trophy.targetValue), 1.0)
    }
}

// MARK: - Autenticazione & Persistenza
extension CashFlowViewModel {
    func authenticateWithBiometrics() {
        guard useFaceID else { return }
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Sblocca CashFlow") { success, _ in
                Task { @MainActor in if success { self.isAuthenticated = true } }
            }
        }
    }
    
    func loginUser(email: String, password: String) -> Bool {
        if let user = currentUser, user.email.lowercased() == email.lowercased() && user.password == password {
            self.isAuthenticated = true
            return true
        }
        return false
    }
    
    func registerUser(user: User) {
        self.currentUser = user
        self.isRegistered = true
        self.isAuthenticated = true
    }
    
    func deleteFullAccount() {
        transactions.removeAll()
        unlockedTrophyIDs.removeAll()
        statsViewsCount = 0
        currentUser = nil
        isRegistered = false
        isAuthenticated = false
        useFaceID = false
        notificationsEnabled = false
        appTheme = 0
        [txKey, trophyKey, userKey].forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }
    
    // MARK: - Persistence Logic
    func saveData() {
        if let encoded = try? JSONEncoder().encode(transactions) { UserDefaults.standard.set(encoded, forKey: txKey) }
    }
    
    func saveUser() {
        if let encoded = try? JSONEncoder().encode(currentUser) { UserDefaults.standard.set(encoded, forKey: userKey) }
    }
    
    func saveTrophies() {
        if let encoded = try? JSONEncoder().encode(Array(unlockedTrophyIDs)) { UserDefaults.standard.set(encoded, forKey: trophyKey) }
    }
    
    func loadData() {
        let storage = UserDefaults.standard
        
        // 1. Carica prima i trofei memorizzati in passato
        if let d = storage.data(forKey: trophyKey),
           let dec = try? JSONDecoder().decode([String].self, from: d) {
            self.unlockedTrophyIDs = Set(dec)
        }
        
        // 2. Carica l'utente
        if let d = storage.data(forKey: userKey),
           let dec = try? JSONDecoder().decode(User.self, from: d) {
            self.currentUser = dec
        }
        
        // 3. Carica le transazioni per ultime
        if let d = storage.data(forKey: txKey),
           let dec = try? JSONDecoder().decode([Transaction].self, from: d) {
            self.transactions = dec
        }
    }
    
    // MARK: - Computed Properties per la Dashboard
    var totalIncomesAllTime: Double {
        transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }
    
    var totalExpensesAllTime: Double {
        transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    var totalBalanceAllTime: Double {
        totalIncomesAllTime - totalExpensesAllTime
    }
}

/*
 import Foundation
 import SwiftUI
 import Combine

 @MainActor
 class CashFlowViewModel: ObservableObject {
     // MARK: - Published Properties
     @Published var transactions: [Transaction] = [] { didSet { saveData(); checkTransactionTrophies() } }
     @Published var currentUser: User? { didSet { saveUser() } }
     @Published var isAuthenticated: Bool = false
     @Published var unlockedTrophyIDs: Set<String> = []
     
     // MARK: - AppStorage (Settings & Stats)
     @AppStorage("statsViewsCount") var statsViewsCount: Int = 0
     @AppStorage("isRegistered") var isRegistered: Bool = false
     @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false
     @AppStorage("useFaceID") var useFaceID: Bool = false { didSet { if useFaceID { unlockTrophy(id: "vault") } } }
     @AppStorage("appTheme") var appTheme: Int = 0 { didSet { unlockTrophy(id: "chameleon") } }
     
     // MARK: - Constants
     internal let txKey = "SavedTransactions"
     internal let userKey = "SavedUser"
     internal let trophyKey = "SavedTrophies"
     
     // MARK: - Initialization
     init() {
         loadData()
         processRecurrentTransactions()
     }
 }
*/
