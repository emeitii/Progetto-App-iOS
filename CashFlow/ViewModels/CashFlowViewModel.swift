import Foundation
import SwiftUI
import Combine
import LocalAuthentication

@MainActor
class CashFlowViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var transactions: [Transaction] = [] { didSet { saveData(); checkTransactionTrophies() } }
    @Published var currentUser: User? { didSet { saveUser() } }
    @Published var isAuthenticated: Bool = false
    @Published var unlockedTrophyIDs: Set<String> = [] // Gestito manualmente da save/load
    
    // Contatore per il trofeo "Visionario"
    @AppStorage("statsViewsCount") var statsViewsCount: Int = 0
    
    // MARK: - AppStorage (Settings)
    @AppStorage("isRegistered") var isRegistered: Bool = false
    
    @AppStorage("useFaceID") var useFaceID: Bool = false {
        didSet {
            if useFaceID { unlockTrophy(id: "vault") }
        }
    }
    
    @AppStorage("appTheme") var appTheme: Int = 0 {
        didSet {
            unlockTrophy(id: "chameleon")
        }
    }
    
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false
    
    private let txKey = "SavedTransactions"
    private let userKey = "SavedUser"
    private let trophyKey = "SavedTrophies"
    
    init() {
        loadData()
        processRecurrentTransactions()
    }
    
    // MARK: - Logica Trofei (Base)
    func unlockTrophy(id: String) {
        if !unlockedTrophyIDs.contains(id) {
            unlockedTrophyIDs.insert(id)
            saveTrophies() // Salva istantaneamente su disco
            print("🏆 Trofeo sbloccato e salvato correttamente: \(id)")
        }
    }
    
    private func checkTransactionTrophies() {
        guard !transactions.isEmpty else { return }
        
        // Pioniere (1 transazione)
        unlockTrophy(id: "pioneer")
        
        // Abitudinario (100 transazioni)
        if transactions.count >= 100 {
            unlockTrophy(id: "regular")
        }
        
        // Big Money (> 5000€)
        if transactions.contains(where: { $0.amount >= 5000 }) {
            unlockTrophy(id: "big_money")
        }
        
        // Orologio Svizzero (3+ ricorrenti)
        let recurrentCount = transactions.filter { $0.recurrence != .none && !$0.isAutomated }.count
        if recurrentCount >= 3 {
            unlockTrophy(id: "swiss_watch")
        }
        
        // Predittore (Data futura)
        if transactions.contains(where: { $0.date > Date() }) {
            unlockTrophy(id: "predictor")
        }
    }
    
    // MARK: - Logica Progressi Trofei (Per la UI)
    
    func currentProgressValue(for trophyID: String) -> Int {
        switch trophyID {
        case "pioneer":
            return transactions.isEmpty ? 0 : 1
        case "regular":
            return transactions.count
        case "big_money":
            return transactions.contains(where: { $0.amount >= 5000 }) ? 1 : 0
        case "visionary":
            return statsViewsCount
        case "error":
            return unlockedTrophyIDs.contains("error") ? 1 : 0
        case "analyst":
            return unlockedTrophyIDs.contains("analyst") ? 1 : 0
        case "vault":
            return useFaceID ? 1 : 0
        case "chameleon":
            return unlockedTrophyIDs.contains("chameleon") ? 1 : 0
        case "swiss_watch":
            return transactions.filter { $0.recurrence != .none && !$0.isAutomated }.count
        case "predictor":
            return transactions.contains(where: { $0.date > Date() }) ? 1 : 0
        default:
            return 0
        }
    }

    func progressPercentage(for trophy: Trophy) -> Double {
        let current = Double(currentProgressValue(for: trophy.id))
        let target = Double(trophy.targetValue)
        return min(current / target, 1.0)
    }
    
    // MARK: - Gestione Transazioni
    func deleteTransaction(at offsets: IndexSet) {
        transactions.remove(atOffsets: offsets)
        unlockTrophy(id: "error")
    }
    
    func trackStatsView() {
        statsViewsCount += 1
        if statsViewsCount >= 5 {
            unlockTrophy(id: "visionary")
        }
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
    
    // MARK: - Calcoli Dashboard & Stats (Filtrati)
    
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
    
    // MARK: - Calcoli Generali (Senza Filtri)
    var totalIncomesAllTime: Double { transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount } }
    var totalExpensesAllTime: Double { transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount } }
    var totalBalanceAllTime: Double { totalIncomesAllTime - totalExpensesAllTime }

    func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "it_IT")
        return formatter.string(from: NSNumber(value: value)) ?? "€ 0,00"
    }

    // MARK: - Autenticazione & Reset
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
    
    func resetAllData() {
        transactions.removeAll()
        unlockedTrophyIDs.removeAll()
        statsViewsCount = 0
        UserDefaults.standard.removeObject(forKey: txKey)
        UserDefaults.standard.removeObject(forKey: trophyKey)
    }
    
    func deleteFullAccount() {
        resetAllData()
        currentUser = nil
        isRegistered = false
        isAuthenticated = false
        useFaceID = false
        appTheme = 0
        UserDefaults.standard.removeObject(forKey: userKey)
    }
    
    // MARK: - Persistenza
    private func saveData() {
        if let encoded = try? JSONEncoder().encode(transactions) { UserDefaults.standard.set(encoded, forKey: txKey) }
    }
    
    private func saveUser() {
        if let encoded = try? JSONEncoder().encode(currentUser) { UserDefaults.standard.set(encoded, forKey: userKey) }
    }
    
    private func saveTrophies() {
        let array = Array(unlockedTrophyIDs)
        if let encoded = try? JSONEncoder().encode(array) {
            UserDefaults.standard.set(encoded, forKey: trophyKey)
            UserDefaults.standard.synchronize()
            print("💾 Dati trofei sincronizzati su disco.")
        }
    }
    
    private func loadData() {
        let storage = UserDefaults.standard
        
        // 1. Carica Transazioni
        if let data = storage.data(forKey: txKey),
           let decoded = try? JSONDecoder().decode([Transaction].self, from: data) {
            self.transactions = decoded
        }
        
        // 2. Carica Utente
        if let data = storage.data(forKey: userKey),
           let decoded = try? JSONDecoder().decode(User.self, from: data) {
            self.currentUser = decoded
        }
        
        // 3. Carica Trofei (Punto cruciale per la permanenza)
        if let data = storage.data(forKey: trophyKey),
           let decodedArray = try? JSONDecoder().decode([String].self, from: data) {
            self.unlockedTrophyIDs = Set(decodedArray)
            print("📖 Trofei ricaricati correttamente: \(self.unlockedTrophyIDs)")
        }
        
        // 4. Esegui check finale
        checkTransactionTrophies()
    }
}
