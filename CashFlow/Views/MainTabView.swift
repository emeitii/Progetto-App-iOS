import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    var body: some View {
        TabView {
            // 1. HOME
            NavigationView {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            
            // 2. MOVIMENTI
            NavigationView {
                TransactionsListView()
            }
            .tabItem {
                Label("Movimenti", systemImage: "list.bullet.rectangle.fill")
            }
            
            // 3. AGGIUNGI
            NavigationView {
                AddTransactionView()
            }
            .tabItem {
                Label("Aggiungi", systemImage: "plus.circle.fill")
            }
            
            // 4. STATISTICHE
            NavigationView {
                StatsView()
            }
            .tabItem {
                Label("Stats", systemImage: "chart.pie.fill")
            }
            
            // 5. PROFILO
            NavigationView {
                ProfileView()
            }
            .tabItem {
                Label("Profilo", systemImage: "person.fill")
            }
        }
        .accentColor(.blue)
    }
}
