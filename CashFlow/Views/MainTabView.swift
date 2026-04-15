import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    var body: some View {
        TabView {
            // 1. HOME
            navigationContainer(for: HomeView(), label: "Home", systemImage: "house.fill")
            
            // 2. MOVIMENTI
            navigationContainer(for: TransactionsListView(), label: "Movimenti", systemImage: "list.bullet.rectangle.fill")
            
            // 3. AGGIUNGI
            navigationContainer(for: AddTransactionView(), label: "Aggiungi", systemImage: "plus.circle.fill")
            
            // 4. STATISTICHE
            navigationContainer(for: StatsView(), label: "Analisi", systemImage: "chart.pie.fill")
            
            // 5. PROFILO
            navigationContainer(for: ProfileView(), label: "Profilo", systemImage: "person.fill")
        }
        .accentColor(.blue) // Colore principale delle icone attive
    }
    
    // MARK: - Helper per evitare ripetizioni
    
    private func navigationContainer<Content: View>(for view: Content, label: String, systemImage: String) -> some View {
        NavigationView {
            view
        }
        .tabItem {
            Label(label, systemImage: systemImage)
        }
    }
}
