/*
import Foundation
import LocalAuthentication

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
    
    // MARK: - Persistence Logic (Private)
    internal func saveData() {
        if let encoded = try? JSONEncoder().encode(transactions) { UserDefaults.standard.set(encoded, forKey: txKey) }
    }
    
    internal func saveUser() {
        if let encoded = try? JSONEncoder().encode(currentUser) { UserDefaults.standard.set(encoded, forKey: userKey) }
    }
    
    internal func saveTrophies() {
        if let encoded = try? JSONEncoder().encode(Array(unlockedTrophyIDs)) { UserDefaults.standard.set(encoded, forKey: trophyKey) }
    }
    
    internal func loadData() {
        let storage = UserDefaults.standard
        if let d = storage.data(forKey: txKey), let dec = try? JSONDecoder().decode([Transaction].self, from: d) { self.transactions = dec }
        if let d = storage.data(forKey: userKey), let dec = try? JSONDecoder().decode(User.self, from: d) { self.currentUser = dec }
        if let d = storage.data(forKey: trophyKey), let dec = try? JSONDecoder().decode([String].self, from: d) { self.unlockedTrophyIDs = Set(dec) }
    }
}
*/
