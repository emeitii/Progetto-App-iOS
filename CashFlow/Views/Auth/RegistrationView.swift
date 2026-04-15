import SwiftUI

struct RegistrationView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    @State private var nome = ""
    @State private var cognome = ""
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var dataNascita = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section("Dati Personali") {
                    TextField("Nome", text: $nome)
                    TextField("Cognome", text: $cognome)
                    TextField("Username", text: $username)
                    DatePicker("Nascita", selection: $dataNascita, displayedComponents: .date)
                }
                
                Section("Sicurezza") {
                    TextField("Email", text: $email)
                        .autocapitalization(.none)
                    SecureField("Password", text: $password)
                }
                
                Button(action: {
                    // Creazione dell'utente basata sul modello Models/User.swift
                    let newUser = User(
                        nome: nome,
                        cognome: cognome,
                        username: username,
                        dataNascita: dataNascita,
                        email: email,
                        password: password
                    )
                    viewModel.registerUser(user: newUser)
                }) {
                    Text("Crea Account")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(nome.isEmpty || email.isEmpty || password.isEmpty)
            }
            .navigationTitle("Benvenuto")
        }
    }
}
