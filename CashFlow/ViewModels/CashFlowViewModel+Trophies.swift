/*
import Foundation

extension CashFlowViewModel {
    
    func unlockTrophy(id: String) {
        if !unlockedTrophyIDs.contains(id) {
            unlockedTrophyIDs.insert(id)
            saveTrophies()
        }
    }
    
    func trackStatsView() {
        statsViewsCount += 1
        if statsViewsCount >= 5 { unlockTrophy(id: "visionary") }
    }
    
    internal func checkTransactionTrophies() {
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
*/
