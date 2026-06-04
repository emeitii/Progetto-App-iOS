import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    @State private var email = ""
    @State private var password = ""
    @State private var showError = false
    
    var body: some View {
        ZStack {
            // Sfondo coerente con l'app
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 35) {
                Spacer()
                
                headerSection
                
                // Form di Input
                VStack(spacing: 20) {
                    customField(placeholder: "Email", text: $email, icon: "envelope.fill", isSecure: false)
                    customField(placeholder: "Password", text: $password, icon: "lock.fill", isSecure: true)
                    
                    if showError {
                        Text("Dati errati o utente non trovato")
                            .foregroundColor(.red)
                            .font(.subheadline)
                            .padding(.top, 5)
                    }
                }
                .padding(.horizontal, 25)
                
                // Azioni
                VStack(spacing: 18) {
                    Button(action: {
                        let success = viewModel.loginUser(email: email, password: password)
                        if !success { showError = true }
                    }) {
                        Text("Accedi")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.blue)
                            .clipShape(Capsule())
                            .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    
                    if viewModel.useFaceID {
                        Button(action: {
                            viewModel.authenticateWithBiometrics()
                        }) {
                            HStack {
                                Image(systemName: "faceid")
                                    .font(.title2)
                                Text("Sblocca con FaceID")
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.blue)
                        }
                    }
                }
                .padding(.horizontal, 25)
                
                Spacer()
                
                // Tasto emergenza discreto
                Button("Resetta tutto") {
                    viewModel.deleteFullAccount()
                }
                .font(.caption2)
                .foregroundColor(.secondary.opacity(0.6))
                .padding(.bottom, 10)
            }
        }
        .onAppear {
            if viewModel.useFaceID {
                viewModel.authenticateWithBiometrics()
            }
        }
    }
    
    // Header stilizzato
    private var headerSection: some View {
        VStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
            }
            
            VStack(spacing: 5) {
                Text("Benvenuto")
                    .font(.largeTitle).bold()
                Text("Inserisci le tue credenziali per continuare")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // Componente per i campi di input personalizzati
    @ViewBuilder
    private func customField(placeholder: String, text: Binding<String>, icon: String, isSecure: Bool) -> some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 25)
            
            if isSecure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
                    .autocapitalization(.none)
            }
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}
