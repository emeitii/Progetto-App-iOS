import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    @State private var showDeleteAlert = false
    
    var body: some View {
        List {
            // Sezione Utente
            Section(header: Text("Profilo")) {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading) {
                        Text(viewModel.currentUser?.username ?? "Utente")
                            .font(.headline)
                        Text(viewModel.currentUser?.email ?? "")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }
            
            // Sezione Obiettivi Rapidi (Sostituisce il vecchio blocco TrophyStorage)
            Section(header: Text("Progressi Obiettivi")) {
                NavigationLink(destination: TrophiesView()) {
                    HStack {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.yellow)
                        Text("Visualizza tutti i trofei")
                        Spacer()
                        Text("\(viewModel.unlockedTrophyIDs.count)/\(TrophyData.allTrophies.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Sezione Impostazioni
            Section(header: Text("Impostazioni")) {
                Toggle(isOn: $viewModel.useFaceID) {
                    Label("Proteggi con FaceID", systemImage: "faceid")
                }
                
                Picker(selection: $viewModel.appTheme, label: Label("Tema App", systemImage: "paintpalette")) {
                    Text("Sistema").tag(0)
                    Text("Chiaro").tag(1)
                    Text("Scuro").tag(2)
                }
            }
            
            // Sezione Pericolo
            Section {
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("Elimina tutti i dati", systemImage: "trash")
                }
            } footer: {
                Text("L'azione è irreversibile. Tutti i dati locali verranno cancellati.")
            }
        }
        .navigationTitle("Profilo")
        .alert("Sei sicuro?", isPresented: $showDeleteAlert) {
            Button("Annulla", role: .cancel) { }
            Button("Elimina", role: .destructive) {
                viewModel.deleteFullAccount()
            }
        } message: {
            Text("Tutte le tue transazioni e i trofei ottenuti andranno perduti.")
        }
    }
}
