//
//  CashFlowApp.swift
//  CashFlow
//
//  Scopo: Root Entry Point dell'applicazione. Governa il ciclo di vita del processo,
//         gestisce l'orchestrazione dello switch dei temi grafici a caldo,
//         intercetta i cambi di fase dell'applicazione (ScenePhase) ed esegue il routing
//         iniziale (Registrazione -> Autenticazione -> Dashboard) basandosi sullo stato del database.
//  Tecnologie: SwiftUI (@main, App, StateObject, ScenePhase, Dynamic Client-Side Routing).
//

import SwiftUI

@main
struct CashFlowApp: App {
    
    // MARK: - Core Architecture Dependency Injection
    
    /// Istanzia l'unica sorgente di verità (Single Source of Truth) dell'applicazione.
    /// Utilizzando `@StateObject`, garantiamo che il ciclo di vita del ViewModel sia legato
    /// a quello dell'intero processo, sopravvivendo ai cambi di vista e ai ricaricamenti.
    @StateObject private var viewModel = CashFlowViewModel()
    
    // MARK: - System Observers
    
    /// Monitora lo stato operativo della scena (Attiva, Background, Inattiva) comunicato dal sistema operativo iOS.
    @Environment(\.scenePhase) var scenePhase
    
    // MARK: - App Scene Body
    var body: some Scene {
        WindowGroup {
            Group {
                // MARK: - State-Driven Routing Matrix (Macchina a Stati di Navigazione)
                /// Architettura deterministica: l'interfaccia reagisce istantaneamente allo stato del modello.
                if !viewModel.isRegistered {
                    // Caso 1: Primo avvio assoluto. L'utente deve compilare l'anagrafica locale.
                    RegistrationView()
                        .environmentObject(viewModel)
                } else if !viewModel.isAuthenticated {
                    // Caso 2: Account esistente ma protetto da vincolo biometrico (Face ID / Passcode).
                    LoginView()
                        .environmentObject(viewModel)
                } else {
                    // Caso 3: Accesso autorizzato. Rendering dell'Hub centrale di navigazione.
                    MainTabView()
                        .environmentObject(viewModel)
                }
            }
            // MARK: - Real-Time Dynamic Theme Engine
            /// Modificatore che forza il core grafico dell'applicazione ad applicare lo schema cromatico desiderato:
            /// tag `0` -> Sincronizzazione automatica con i sensori di luminosità del sistema operativo (`nil`).
            /// tag `1` -> Forzatura Light Mode permanente.
            /// tag `2` -> Forzatura Dark Mode permanente (Aesthetic).
            .preferredColorScheme(
                viewModel.appTheme == 0 ? nil : (viewModel.appTheme == 1 ? .light : .dark)
            )
            
            // MARK: - OS Cycle Hook (Automazione Transazioni Ricorrenti)
            /// Intercetta in modo asincrono la transizione di fase dell'applicazione tramite la API nativa.
            .onChange(of: scenePhase) { oldPhase, newPhase in
                /// Quando l'applicazione passa da uno stato sospeso o di background alla fase `.active`
                /// (ovvero quando l'utente la apre o la riporta in primo piano), il sistema risveglia il cronometro interno.
                if newPhase == .active {
                    /// Esegue la scansione retroattiva del database per verificare se sono scaduti i termini
                    /// di inserimento per spese o entrate fisse/periodiche (es. stipendi, abbonamenti mensili).
                    viewModel.processRecurrentTransactions()
                }
            }
        }
    }
}
