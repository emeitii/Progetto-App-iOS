import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    @State private var email = ""
    @State private var password = ""
    @State private var showError = false
    
    var body: some View {
        VStack(spacing: 25) {
            headerSection
            
            VStack(spacing: 15) {
                TextField("Email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .padding(.horizontal)
                
                SecureField("Password", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
            }
            
            if showError {
                Text("Dati errati o utente non trovato")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            VStack(spacing: 12) {
                Button(action: {
                    // Usiamo direttamente il viewModel
                    let success = viewModel.loginUser(email: email, password: password)
                    if !success {
                        showError = true
                    }
                }) {
                    Text("Accedi con Password")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                
                // Se il FaceID è attivo, mostriamo il tasto rapido
                if viewModel.useFaceID {
                    Button(action: {
                        viewModel.authenticateWithBiometrics()
                    }) {
                        HStack {
                            Image(systemName: "faceid")
                            Text("Usa FaceID")
                        }
                    }
                }
            }
            .padding()
            
            // Tasto di emergenza per lo sviluppo (opzionale)
            Button("Resetta tutto") {
                viewModel.deleteFullAccount()
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .onAppear {
            if viewModel.useFaceID {
                viewModel.authenticateWithBiometrics()
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Accesso Richiesto")
                .font(.title).bold()
        }
    }
}
