import SwiftUI

@main
struct CashFlowApp: App {
    @StateObject private var viewModel = CashFlowViewModel()
    @Environment(\.scenePhase) var scenePhase
    
    var body: some Scene {
        WindowGroup {
            Group {
                if !viewModel.isRegistered {
                    RegistrationView().environmentObject(viewModel)
                } else if !viewModel.isAuthenticated {
                    LoginView().environmentObject(viewModel)
                } else {
                    MainTabView().environmentObject(viewModel)
                }
            }
            // --- LOGICA CAMBIO TEMA ---
            .preferredColorScheme(
                viewModel.appTheme == 0 ? nil : (viewModel.appTheme == 1 ? .light : .dark)
            )
            .onChange(of: scenePhase) {oldPhase, newPhase in
                if newPhase == .active {
                    viewModel.processRecurrentTransactions()
                }
            }
        }
    }
}
