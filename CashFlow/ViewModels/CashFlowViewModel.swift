//
//  CashFlowViewModel.swift
//  CashFlow
//
//  Scopo: Gestisce lo stato globale dell'applicazione, la logica di business,
//         il calcolo delle statistiche finanziarie, il sistema di gamification (trofei)
//         e la persistenza dei dati locali.
//  Architettura: MVVM (ViewModel) operante sul Main Thread (@MainActor).
//  Tecnologie: SwiftUI, Combine, LocalAuthentication (FaceID), UserNotifications (Push Locali).
//

import Foundation
import SwiftUI
import Combine
import LocalAuthentication
import UserNotifications

@MainActor
class CashFlowViewModel: ObservableObject {
    
    // MARK: - Published Properties (Stato Reattivo della UI)
    
    /// Lista storica di tutte le transazioni inserite dall'utente.
    /// Il blocco `didSet` garantisce il salvataggio automatico e la verifica dei trofei ad ogni modifica.
    @Published var transactions: [Transaction] = [] {
        didSet {
            saveData()
            checkTransactionTrophies()
        }
    }
    
    /// Informazioni del profilo utente corrente (es. nome, email).
    @Published var currentUser: User? {
        didSet {
            saveUser()
        }
    }
    
    /// Flag di controllo che indica se l'utente ha superato la schermata di login/autenticazione.
    @Published var isAuthenticated: Bool = false
    
    /// Insieme (Set) contenente gli ID univoci di tutti i trofei sbloccati dall'utente.
    @Published var unlockedTrophyIDs: Set<String> = []
    
    // MARK: - AppStorage (Persistenza Leggera dei Settings)
    
    /// Contatore delle volte in cui l'utente ha consultato la schermata delle statistiche (per trofeo Visionario).
    @AppStorage("statsViewsCount") var statsViewsCount: Int = 0
    
    /// Flag che indica se l'utente ha completato la prima registrazione a schermo.
    @AppStorage("isRegistered") var isRegistered: Bool = false
    
    /// Stato di attivazione delle notifiche push all'interno delle impostazioni dell'app.
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false
    
    /// Preferenza utente per l'utilizzo del FaceID/TouchID all'avvio dell'applicazione.
    @AppStorage("useFaceID") var useFaceID: Bool = false {
        didSet {
            if useFaceID { unlockTrophy(id: "vault") }
        }
    }
    
    /// Indice del tema selezionato (0 = Sistema, 1 = Chiaro, 2 = Scuro).
    @AppStorage("appTheme") var appTheme: Int = 0 {
        didSet {
            unlockTrophy(id: "chameleon")
        }
    }
    
    // MARK: - Constants (Chiavi per UserDefaults)
    private let txKey = "SavedTransactions"
    private let userKey = "SavedUser"
    private let trophyKey = "SavedTrophies"
    
    // MARK: - Initialization
    /// Costruttore della classe: recupera i dati storici e processa i movimenti ricorrenti pianificati.
    init() {
        loadData()
        processRecurrentTransactions()
    }
}

// MARK: - Gestione Transazioni & Ricorrenze
extension CashFlowViewModel {
    
    /// Elimina una transazione dall'array tramite l'indice della List e sblocca il trofeo nascosto "Error".
    func deleteTransaction(at offsets: IndexSet) {
        transactions.remove(atOffsets: offsets)
        unlockTrophy(id: "error")
    }
    
    /// Algoritmo di automazione per le transazioni ricorrenti.
    /// Controlla se sono passati i termini temporali dall'ultima generazione e crea i movimenti automatici.
    func processRecurrentTransactions() {
        let now = Date()
        var newTransactions: [Transaction] = []
        
        for i in 0..<transactions.count {
            let tx = transactions[i]
            // Salta i movimenti non ricorrenti o quelli già automatizzati dal sistema
            guard tx.recurrence != .none && !tx.isAutomated else { continue }
            
            var referenceDate = tx.lastGeneratedDate ?? tx.date
            
            // Ciclo condizionale: genera transazioni finché la data pianificata è antecedente o uguale ad oggi
            while let nextDate = calculateNextDate(from: referenceDate, recurrence: tx.recurrence), nextDate <= now {
                let autoTx = Transaction(
                    title: tx.title,
                    amount: tx.amount,
                    date: nextDate,
                    type: tx.type,
                    category: tx.category,
                    recurrence: .none,
                    isAutomated: true
                )
                newTransactions.append(autoTx)
                referenceDate = nextDate
                transactions[i].lastGeneratedDate = nextDate
            }
        }
        
        // Se ci sono nuove transazioni generate, le unisce allo storico e le riordina per data decrescente
        if !newTransactions.isEmpty {
            transactions.append(contentsOf: newTransactions)
            transactions.sort(by: { $0.date > $1.date })
            saveData()
        }
    }
    
    /// Funzione Helper: Calcola la data successiva esatta in base al tipo di ricorrenza tramite Calendar.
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
    
    /// Filtra l'array globale delle transazioni in base al periodo temporale selezionato (Settimana, Mese, Anno, Tutto).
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

    /// Somma totale di tutte le Entrate nel periodo filtrato.
    func totalIncomes(for filter: TimeFilter) -> Double {
        filteredTransactions(for: filter).filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }

    /// Somma totale di tutte le Uscite nel periodo filtrato.
    func totalExpenses(for filter: TimeFilter) -> Double {
        filteredTransactions(for: filter).filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }

    /// Calcola il bilancio netto (Entrate - Uscite) del periodo filtrato.
    func netBalance(for filter: TimeFilter) -> Double {
        totalIncomes(for: filter) - totalExpenses(for: filter)
    }

    /// Raggruppa le transazioni per categoria, ne calcola il rispettivo totale e le ordina dal valore più alto.
    /// Utilizzato per popolare i grafici e i breakdown delle spese della Dashboard.
    func transactionsByCategory(for filter: TimeFilter, type: TransactionType) -> [(category: Category, total: Double)] {
        let filtered = filteredTransactions(for: filter).filter { $0.type == type }
        let grouped = Dictionary(grouping: filtered) { $0.category }
        return grouped.map { (category: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.total > $1.total }
    }
    
    /// Formatta un valore numerico (Double) in formato valuta locale (Euro - it_IT).
    func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "it_IT")
        return formatter.string(from: NSNumber(value: value)) ?? "€ 0,00"
    }
}

// MARK: - Sistema Trofei & Notifiche (Gamification)
extension CashFlowViewModel {
    
    /// Richiede al sistema operativo iOS i permessi per l'invio di notifiche push locali (Avvisi, Suoni, Badge).
    /// Se concessi, attiva lo stato e sblocca istantaneamente il trofeo "Il Postino".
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

    /// Inserisce l'ID di un trofeo all'interno del Set degli sbloccati (se non già presente) e genera un feedback aptico di successo.
    func unlockTrophy(id: String) {
        if !unlockedTrophyIDs.contains(id) {
            unlockedTrophyIDs.insert(id)
            saveTrophies()
            
            // Generazione haptic feedback fisico sui dispositivi supportati
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
    
    /// Traccia l'apertura delle schermate di statistica incrementando il contatore e sbloccando il trofeo "Visionario".
    func trackStatsView() {
        statsViewsCount += 1
        if statsViewsCount >= 50 { unlockTrophy(id: "visionary") }
    }
    
    /// Analisi predittiva e quantitativa dello storico transazioni per l'attivazione automatica dei trofei di spesa.
    private func checkTransactionTrophies() {
        guard !transactions.isEmpty else { return }
        
        unlockTrophy(id: "pioneer") // Sbloccato alla prima transazione in assoluto
        if transactions.count >= 100 { unlockTrophy(id: "regular") } // 100 transazioni registrate
        if transactions.contains(where: { $0.amount >= 5000 }) { unlockTrophy(id: "big_money") } // Singolo movimento >= 5000€
        
        // Controllo sui movimenti ricorrenti attivi inseriti manualmente
        let recurrentCount = transactions.filter { $0.recurrence != .none && !$0.isAutomated }.count
        if recurrentCount >= 3 { unlockTrophy(id: "swiss_watch") }
        
        // Verifica se ci sono transazioni con date future pianificate
        if transactions.contains(where: { $0.date > Date() }) { unlockTrophy(id: "predictor") }
    }
    
    /// Calcola e restituisce il valore numerico attuale del progresso per un determinato trofeo.
    func currentProgressValue(for trophyID: String) -> Int {
        switch trophyID {
        case "pioneer": return transactions.isEmpty ? 0 : 1
        case "regular": return transactions.count
        case "big_money": return transactions.contains(where: { $0.amount >= 5000 }) ? 1 : 0
        case "visionary": return statsViewsCount
        case "vault": return useFaceID ? 1 : 0
        case "chameleon": return appTheme != 0 ? 1 : 0
        case "postino": return notificationsEnabled ? 1 : 0
        case "swiss_watch": return transactions.filter { $0.recurrence != .none && !$0.isAutomated }.count
        case "predictor": return transactions.contains(where: { $0.date > Date() }) ? 1 : 0
        default: return unlockedTrophyIDs.contains(trophyID) ? 1 : 0
        }
    }

    /// Calcola il valore percentuale (da 0.0 a 1.0) di completamento di un trofeo per riempire le barre grafiche (ProgressView).
    func progressPercentage(for trophy: Trophy) -> Double {
        let current = Double(currentProgressValue(for: trophy.id))
        return min(current / Double(trophy.targetValue), 1.0)
    }
}

// MARK: - Autenticazione & Persistenza (Sicurezza e Data Storage)
extension CashFlowViewModel {
    
    /// Interfaccia con il framework LocalAuthentication per richiedere lo sblocco biometrico (FaceID o TouchID).
    func authenticateWithBiometrics() {
        guard useFaceID else { return }
        let context = LAContext()
        var error: NSError?
        
        // Verifica se l'hardware del dispositivo supporta la biometria
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Sblocca CashFlow") { success, _ in
                Task { @MainActor in
                    if success { self.isAuthenticated = true }
                }
            }
        }
    }
    
    /// Funzione di verifica delle credenziali d'accesso (Email e Password) per il Login dell'utente.
    func loginUser(email: String, password: String) -> Bool {
        if let user = currentUser, user.email.lowercased() == email.lowercased() && user.password == password {
            self.isAuthenticated = true
            return true
        }
        return false
    }
    
    /// Registra un nuovo utente memorizzandone le info e forzando l'autenticazione immediata.
    func registerUser(user: User) {
        self.currentUser = user
        self.isRegistered = true
        self.isAuthenticated = true
    }
    
    /// Procedura distruttiva di reset totale: cancella l'intero database locale e svuota le chiavi in UserDefaults.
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
    
    // MARK: - Data Encoders & Decoders (JSON Persistence)
    
    /// Codifica in JSON l'array delle transazioni e lo scrive nella memoria permanente di `UserDefaults`.
    func saveData() {
        if let encoded = try? JSONEncoder().encode(transactions) { UserDefaults.standard.set(encoded, forKey: txKey) }
    }
    
    /// Codifica in JSON le informazioni del profilo utente e le salva in `UserDefaults`.
    func saveUser() {
        if let encoded = try? JSONEncoder().encode(currentUser) { UserDefaults.standard.set(encoded, forKey: userKey) }
    }
    
    /// Converte il set dei trofei in Array, lo codifica in JSON e lo salva in `UserDefaults`.
    func saveTrophies() {
        if let encoded = try? JSONEncoder().encode(Array(unlockedTrophyIDs)) { UserDefaults.standard.set(encoded, forKey: trophyKey) }
    }
    
    /// Pipeline critica di Boot: Carica tutti i dati conservati in UserDefaults all'avvio.
    /// L'ordine è vincolato per caricare i Trofei per PRIMI, evitando conflitti di sincronizzazione con il ricalcolo delle transazioni.
    func loadData() {
        let storage = UserDefaults.standard
        
        // 1. Carica prima i trofei memorizzati in passato
        if let d = storage.data(forKey: trophyKey),
           let dec = try? JSONDecoder().decode([String].self, from: d) {
            self.unlockedTrophyIDs = Set(dec)
        }
        
        // 2. Carica il profilo utente
        if let d = storage.data(forKey: userKey),
           let dec = try? JSONDecoder().decode(User.self, from: d) {
            self.currentUser = dec
        }
        
        // 3. Carica la lista dei movimenti (fa scattare l'eventuale re-check in sicurezza)
        if let d = storage.data(forKey: txKey),
           let dec = try? JSONDecoder().decode([Transaction].self, from: d) {
            self.transactions = dec
        }
    }
    
    // MARK: - Computed Properties per la Dashboard (Statistiche Storiche Globali)
    
    /// Calcola la somma di tutte le entrate registrate dall'inizio dell'utilizzo dell'app.
    var totalIncomesAllTime: Double {
        transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }
    
    /// Calcola la somma di tutte le spese registrate dall'inizio dell'utilizzo dell'app.
    var totalExpensesAllTime: Double {
        transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    /// Calcola il patrimonio netto complessivo (Entrate storiche - Uscite storiche).
    var totalBalanceAllTime: Double {
        totalIncomesAllTime - totalExpensesAllTime
    }
}
