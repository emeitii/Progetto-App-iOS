//
//  UserDetailView.swift
//  CashFlow
//
//  Scopo: Schermata di dettaglio e modifica dei dati anagrafici dell'utente.
//         Consente l'aggiornamento controllato di nome, cognome, username e data di nascita,
//         mantenendo l'indirizzo email bloccato come identificativo univoco primario.
//  Tecnologie: SwiftUI (Form/List, Custom Control Bindings, Focus Management, State Initialization).
//

import SwiftUI

/// Vista transazionale dedicata all'editing e alla validazione delle informazioni personali dell'account utente.
struct UserDetailView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Sorgente di verità globale per l'accesso e la persistenza dei dati del profilo utente.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    /// Azione di sistema recuperata dall'ambiente (`Environment`) per effettuare il pop programmato della vista.
    @Environment(\.dismiss) var dismiss
    
    // MARK: - Local Editing States (Buffer Temporaneo)
    /// Variabili di stato locali utilizzate come buffer temporaneo per intercettare le modifiche dell'utente.
    /// Impediscono variazioni incontrollate o asincrone sul ViewModel prima del commit finale.
    @State private var editedUsername: String = ""
    @State private var editedFirstName: String = ""
    @State private var editedLastName: String = ""
    @State private var editedBirthDate: Date = Date()
    
    // MARK: - Ingegneria della Validazione (Business Logic)
    
    /// Proprietà computata di confronto differenziale. Restituisce `true` se almeno uno dei campi
    /// locali differisce dallo stato originale salvato nel database.
    private var hasChanges: Bool {
        guard let user = viewModel.currentUser else { return false }
        
        return editedUsername != user.username ||
               editedFirstName != user.nome ||
               editedLastName != user.cognome ||
               !Calendar.current.isDate(editedBirthDate, inSameDayAs: user.dataNascita)
    }

    // MARK: - View Body
    var body: some View {
        List {
            // SEZIONE 1: Campi modificabili
            Section(header: Text("Informazioni Personali")) {
                EditableRow(label: "Username", text: $editedUsername)
                EditableRow(label: "Nome", text: $editedFirstName)
                EditableRow(label: "Cognome", text: $editedLastName)
                
                DatePicker("Data di nascita", selection: $editedBirthDate, displayedComponents: .date)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            // SEZIONE 2: Credenziali e vincoli di sistema (Read-Only)
            Section(header: Text("Credenziali"), footer: Text("L'email è collegata al tuo account e non può essere modificata.")) {
                HStack {
                    Text("Email").foregroundColor(.secondary)
                    Spacer()
                    Text(viewModel.currentUser?.email ?? "N/D").foregroundColor(.gray)
                }
            }
            
            // SEZIONE 3: Persistenza e Commit dei Dati
            Section {
                Button(action: saveChanges) {
                    Text("Salva Modifiche")
                        .frame(maxWidth: .infinity)
                        .bold()
                }
                /// Ottimizzazione Ergonomica: Il bottone rimane disabilitato se il buffer locale coincide
                /// perfettamente con i dati presenti sul database, evitando cicli di scrittura inutili su disco.
                .disabled(!hasChanges)
            }
        }
        // MARK: - View Modifiers & Gestione Ergonomica
        .navigationTitle("Dettagli Profilo")
        .navigationBarTitleDisplayMode(.inline)
        
        /// Ciclo di vita: inizializza il buffer locale copiando i dati correnti del profilo non appena la vista appare a schermo.
        .onAppear(perform: loadUserData)
        
        /// Soluzione Globale di Dismiss della Tastiera (UX Seamless).
        /// Intercetta qualsiasi tocco effettuato sulle aree vuote della lista ed esegue il reset del primo risponditore
        /// di sistema (resignFirstResponder), chiudendo la tastiera in modo naturale senza bisogno di un tasto dedicato.
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
    // MARK: - Controller Functions (Metodi Privati)
    
    /// Popola lo stato locale della vista estraendo le informazioni dall'istanza utente presente nel ViewModel.
    private func loadUserData() {
        if let user = viewModel.currentUser {
            editedUsername = user.username
            editedFirstName = user.nome
            editedLastName = user.cognome
            editedBirthDate = user.dataNascita
        }
    }
    
    /// Convalida e scrive definitivamente le modifiche nel modello persistente.
    private func saveChanges() {
        guard var updatedUser = viewModel.currentUser else { return }
        // Mappatura e riversamento dei dati dal buffer locale al modello
        updatedUser.username = editedUsername
        updatedUser.nome = editedFirstName
        updatedUser.cognome = editedLastName
        updatedUser.dataNascita = editedBirthDate
        
        // Esegue il salvataggio atomico e la serializzazione tramite il ViewModel
        viewModel.registerUser(user: updatedUser)
        
        // Esegue il pop della schermata tornando alla ProfileView con un'animazione fluida nativa
        dismiss()
    }
}

// MARK: - Componente Atomico Esterno (Reusable Interface Component)

/// Riga formattata riutilizzabile composta da un'etichetta descrittiva e un campo di input testuale.
struct EditableRow: View {
    let label: String
    
    /// Connessione bidirezionale reattiva (`@Binding`) verso lo stato locale della vista contenitrice.
    @Binding var text: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
                .frame(width: 100, alignment: .leading) // Allineamento fisso e simmetrico di tutte le label (Aesthetic)
            
            TextField("Inserisci \(label.lowercased())", text: $text)
                .fontWeight(.medium)
                
                /// Sostituisce il tasto generico di "Invio" della tastiera con l'azione semantica "Fine" (`.done`).
                /// Questo comunica visivamente all'utente che il completamento del campo chiuderà il focus.
                .submitLabel(.done)
        }
    }
}
