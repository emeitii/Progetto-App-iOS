import SwiftUI

struct UserDetailView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    @Environment(\.dismiss) var dismiss
    
    // Stati locali per la modifica
    @State private var editedUsername: String = ""
    @State private var editedFirstName: String = ""
    @State private var editedLastName: String = ""
    @State private var editedBirthDate: Date = Date()
    
    // MARK: - Logica
    private var hasChanges: Bool {
        guard let user = viewModel.currentUser else { return false }
        
        return editedUsername != user.username ||
               editedFirstName != user.nome ||
               editedLastName != user.cognome ||
               !Calendar.current.isDate(editedBirthDate, inSameDayAs: user.dataNascita)
    }

    var body: some View {
        List {
            Section(header: Text("Informazioni Personali")) {
                EditableRow(label: "Username", text: $editedUsername)
                EditableRow(label: "Nome", text: $editedFirstName)
                EditableRow(label: "Cognome", text: $editedLastName)
                
                DatePicker("Data di nascita", selection: $editedBirthDate, displayedComponents: .date)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            Section(header: Text("Credenziali"), footer: Text("L'email è collegata al tuo account e non può essere modificata.")) {
                HStack {
                    Text("Email").foregroundColor(.secondary)
                    Spacer()
                    Text(viewModel.currentUser?.email ?? "N/D").foregroundColor(.gray)
                }
            }
            
            Section {
                Button(action: saveChanges) {
                    Text("Salva Modifiche")
                        .frame(maxWidth: .infinity)
                        .bold()
                }
                .disabled(!hasChanges)
            }
        }
        .navigationTitle("Dettagli Profilo")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadUserData)
        .onTapGesture {
            // Chiude la tastiera ovunque l'utente tocchi
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
    private func loadUserData() {
        if let user = viewModel.currentUser {
            editedUsername = user.username
            editedFirstName = user.nome
            editedLastName = user.cognome
            editedBirthDate = user.dataNascita
        }
    }
    
    private func saveChanges() {
        guard var updatedUser = viewModel.currentUser else { return }
        updatedUser.username = editedUsername
        updatedUser.nome = editedFirstName
        updatedUser.cognome = editedLastName
        updatedUser.dataNascita = editedBirthDate
        
        viewModel.registerUser(user: updatedUser)
        dismiss()
    }
}

// MARK: - Componente Esterno
struct EditableRow: View {
    let label: String
    @Binding var text: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
                .frame(width: 100, alignment: .leading)
            TextField("Inserisci \(label.lowercased())", text: $text)
                .fontWeight(.medium)
                .submitLabel(.done) // Cambia il tasto "Invio" in "Fine"
        }
    }
}
