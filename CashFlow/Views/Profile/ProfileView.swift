import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    @State private var showDeleteAlert = false
    
    var body: some View {
        List {
            userHeaderSection
            
            progressSection
            
            settingsSection
            
            dangerSection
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
    
    // MARK: - Sottoviste
    
    private var userHeaderSection: some View {
            Section(header: Text("Profilo")) {
                // Avvolgiamo il contenuto in un NavigationLink per l'espansione
                NavigationLink(destination: UserDetailView()) {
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
            }
        }
    
    private var progressSection: some View {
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
    }
    
    private var settingsSection: some View {
        Section(header: Text("Impostazioni")) {
            // Usiamo un Binding esplicito per evitare errori di compilazione sul viewModel
            Toggle(isOn: Binding(
                get: { viewModel.useFaceID },
                set: { viewModel.useFaceID = $0 }
            )) {
                Label("Proteggi con FaceID", systemImage: "faceid")
            }
            
            Picker(selection: Binding(
                get: { viewModel.appTheme },
                set: { viewModel.appTheme = $0 }
            ), label: Label("Tema App", systemImage: "paintpalette")) {
                Text("Sistema").tag(0)
                Text("Chiaro").tag(1)
                Text("Scuro").tag(2)
            }
        }
    }
    
    private var dangerSection: some View {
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
}
