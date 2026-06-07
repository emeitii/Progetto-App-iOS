//
//  MainTabView.swift
//  CashFlow
//
//  Scopo: Architettura di routing e coordinamento principale dell'interfaccia utente.
//         Definisce l'infrastruttura a schede (Tab Bar) per l'accesso ai macro-moduli dell'app,
//         avvolgendo ciascun modulo in un proprio stack di navigazione isolato.
//  Tecnologie: SwiftUI (TabView, NavigationStack/NavigationView, Generics, ViewBuilder).
//

import SwiftUI

/// L'Hub di navigazione principale a tab che organizza il flusso dell'esperienza utente (UX).
struct MainTabView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Iniettato a livello globale, garantisce che ogni vista figlia istanziata all'interno
    /// dei Tab possa accedere reattivamente allo stesso stato logico e finanziario.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - View Body
    var body: some View {
        TabView {
            // 1. DASHBOARD PRINCIPALE (Home)
            navigationContainer(for: HomeView(), label: "Home", systemImage: "house.fill")
            
            // 2. REGISTRO STORICO (Lista Transazioni)
            navigationContainer(for: TransactionsListView(), label: "Movimenti", systemImage: "list.bullet.rectangle.fill")
            
            // 3. MODULO DI INSERIMENTO (Aggiungi Movimento)
            navigationContainer(for: AddTransactionView(), label: "Aggiungi", systemImage: "plus.circle.fill")
            
            // 4. BUSINESS INTELLIGENCE (Grafici e Analisi)
            navigationContainer(for: StatsView(), label: "Analisi", systemImage: "chart.pie.fill")
            
            // 5. PANNELLO DI CONTROLLO (Impostazioni e Profilo)
            navigationContainer(for: ProfileView(), label: "Profilo", systemImage: "person.fill")
        }
        /// Configura il colore di accento globale per i componenti attivi e selezionati della Tab Bar,
        /// garantendo una firma visiva coerente ed elegante (Aesthetic).
        .accentColor(.blue)
    }
}

// MARK: - Navigation Architectural Helpers (Ingegnerizzazione del Codice)
extension MainTabView {
    
    /// Genera un contenitore standardizzato inserendo la vista passata in input all'interno di uno stack di navigazione.
    ///
    /// - Parameters:
    ///   - view: La vista concreta (conforme al protocollo `View`) da renderizzare come modulo principale.
    ///   - label: La stringa testuale visualizzata sotto l'icona nella TabBar.
    ///   - systemImage: L'identificativo SF Symbol associato all'icona di navigazione.
    /// - Returns: Una vista strutturata e registrata come elemento della TabView.
    ///
    /// - Note: Sfrutta i **Generics** (`<Content: View>`) per accettare in modo astratto qualsiasi tipo di layout,
    ///         centralizzando la manutenzione dei container di navigazione in un unico blocco logico.
    private func navigationContainer<Content: View>(for view: Content, label: String, systemImage: String) -> some View {
        NavigationView {
            view
        }
        .tabItem {
            Label(label, systemImage: systemImage)
        }
    }
}
