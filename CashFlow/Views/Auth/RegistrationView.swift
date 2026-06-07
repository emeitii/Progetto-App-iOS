//
//  RegistrationView.swift
//  CashFlow
//
//  Scopo: Schermata di registrazione (Sign Up). Permette la creazione di un nuovo
//         profilo utente, raccogliendo dati personali e credenziali di sicurezza,
//         per poi istanziare e salvare l'oggetto User nel database locale.
//  Tecnologie: SwiftUI (NavigationView, Form, Section, DatePicker, EnvironmentObject, State).
//

import SwiftUI

/// Vista dedicata alla registrazione dell'utente e all'inizializzazione del profilo di cassa.
struct RegistrationView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Inietta il ViewModel globale dell'applicazione.
    /// Utilizzato per richiamare la funzione centralizzata di registrazione e salvataggio del profilo.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - Local States (Stati Privati per il Form)
    
    @State private var nome = ""
    @State private var cognome = ""
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var dataNascita = Date()
    
    // MARK: - View Body
    var body: some View {
        NavigationView {
            /// Sfrutta il componente `Form` nativo di iOS per ereditare automaticamente il design
            /// standard delle impostazioni di sistema, garantendo pulizia visiva e coerenza grafica.
            Form {
                
                // SECTION 1: Informazioni Anagrafiche
                Section("Dati Personali") {
                    TextField("Nome", text: $nome)
                    TextField("Cognome", text: $cognome)
                    TextField("Username", text: $username)
                    
                    // Selettore della data nativo, configurato in modalità solo data (esclude l'orario)
                    DatePicker("Nascita", selection: $dataNascita, displayedComponents: .date)
                }
                
                // SECTION 2: Credenziali e Account Security
                Section("Sicurezza") {
                    TextField("Email", text: $email)
                        .autocapitalization(.none) // Disattiva il maiuscolo automatico per velocizzare l'inserimento
                    
                    SecureField("Password", text: $password) // Maschera i caratteri digitati a tutela della privacy
                }
                
                // SECTION 3: Call to Action (Pulsante di Invio)
                Button(action: {
                    // 1. Istanzia la struttura del modello User inserendo i dati raccolti dal form
                    let newUser = User(
                        nome: nome,
                        cognome: cognome,
                        username: username,
                        dataNascita: dataNascita,
                        email: email,
                        password: password
                    )
                    
                    // 2. Trasmette l'oggetto al ViewModel per la persistenza dei dati (UserDefaults)
                    viewModel.registerUser(user: newUser)
                }) {
                    Text("Crea Account")
                        .frame(maxWidth: .infinity) // Estende l'area di tap a tutta la larghezza disponibile
                }
                /// Applica lo stile prominente di Apple (sfondo blu pieno, testo bianco) per evidenziare l'azione principale.
                .buttonStyle(.borderedProminent)
                
                // MARK: - Validazione dei Dati (UX Guardrail)
                /// Logica di controllo reattiva: il pulsante è disabilitato se i campi critici sono vuoti.
                /// Questo impedisce l'invio al database di record corrotti o incompleti.
                .disabled(nome.isEmpty || email.isEmpty || password.isEmpty)
            }
            // Titolo della barra di navigazione superiore
            .navigationTitle("Benvenuto")
        }
    }
}
