import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    @State private var email = ""
    @State private var password = ""
    @State private var showError = false
    
    var body: some View {
        // Creiamo un riferimento locale esplicito
        let vm = viewModel
        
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
                Text("Dati errati")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            // Sezione pulsanti che usa il riferimento 'vm'
            VStack(spacing: 12) {
                Button(action: {
                    // Usando 'vm' invece di 'viewModel', eliminiamo l'errore di subscript
                    let success = vm.loginUser(email: email, password: password)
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
                
                if vm.useFaceID {
                    Button(action: {
                        vm.authenticateWithBiometrics()
                    }) {
                        HStack {
                            Image(systemName: "faceid")
                            Text("Usa FaceID")
                        }
                    }
                }
            }
            .padding()
            
            Button("Resetta tutto") {
                vm.deleteFullAccount()
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .onAppear {
            if vm.useFaceID {
                vm.authenticateWithBiometrics()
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
