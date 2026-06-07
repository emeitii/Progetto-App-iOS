//
//  ProfileView.swift
//  CashFlow
//
//  Scopo: Schermata del profilo e delle preferenze di sistema.
//         Consente di gestire le informazioni utente, monitorare la gamification (trofei),
//         configurare l'hardware (Face ID, Notifiche), cambiare il tema grafico
//         e gestire la distruzione controllata del database locale.
//  Tecnologie: SwiftUI (List, NavigationLink, Custom Binding, Destructive Alert), Hardware Sync.
//

import SwiftUI

/// Vista di configurazione e amministrazione del profilo e delle preferenze di sistema dell'utente.
struct ProfileView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Sorgente di verità globale per l'accesso e la modifica delle impostazioni utente.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - UI Control States
    
    /// Stato booleano per controllare l'attivazione dell'alert distruttivo di cancellazione account.
    @State private var showDeleteAlert = false
    
    // MARK: - View Body
    var body: some View {
        List {
            userHeaderSection   // 1. Informazioni anagrafiche utente (Dettaglio)
            progressSection     // 2. Modulo Gamification (Trofei e Avanzamento)
            settingsSection     // 3. Pannello preferenze hardware e software (Notifiche, Face ID, Temi)
            dangerSection       // 4. Sezione di sicurezza distruttiva (Zone di pericolo)
        }
        /// Disabilita lo scroll quando il contenuto entra perfettamente nello schermo,
        /// bloccando l'interfaccia ed evitando rimbalzi antiestetici (Aesthetic).
        .scrollDisabled(true)
        .navigationTitle("Profilo")
        
        // MARK: - Destructive Guardrail (Alert di Sicurezza)
        /// Finestra di dialogo asincrona che costringe l'utente a confermare l'azione distruttiva.
        /// L'opzione "Elimina" è marchiata con il ruolo `.destructive` (testo rosso automatico).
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

// MARK: - View Extensions (Scomposizione Modulare del Layout)
extension ProfileView {
    
    // =========================================================================
    // MARK: - LOGICA DI ALLINEAMENTO DATI (Ingegnerizzazione Contatore)
    // =========================================================================
    
    /// Calcola dinamicamente il numero di trofei sbloccati escludendo eventuali ID obsoleti o ridenominati.
    ///
    /// - Note: Garantisce l'integrità dei dati (Data Integrity) visivi. Esegue un'intersezione logica
    ///         tra il Set locale memorizzato su disco e la lista tipizzata in `TrophyData.allTrophies`,
    ///         impedendo a eventuali residui di cache di falsare il contatore della UI (Aesthetic).
    private var verifiedUnlockedTrophiesCount: Int {
        viewModel.unlockedTrophyIDs.filter { unlockedID in
            TrophyData.allTrophies.contains(where: { systemTrophy in
                systemTrophy.id == unlockedID
            })
        }.count
    }
    
    // =========================================================================
    // MARK: - SUBVIEWS (Sezioni di Rendering Grafico)
    // =========================================================================
    
    // SECTION 1: Intestazione e Navigazione Dettaglio Utente
    private var userHeaderSection: some View {
        Section(header: Text("Profilo")) {
            NavigationLink(destination: UserDetailView()) {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading, spacing: 4) {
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
    
    // SECTION 2: Gamification & Obiettivi Sbloccati
    private var progressSection: some View {
        Section(header: Text("Progressi Obiettivi")) {
            NavigationLink(destination: TrophiesView()) {
                HStack {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                    Text("Visualizza tutti i trofei")
                    
                    Spacer()
                    
                    // Sincronizzazione difensiva del contatore tramite proprietà computata
                    Text("\(verifiedUnlockedTrophiesCount)/\(TrophyData.allTrophies.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    // SECTION 3: Preferenze Tecniche (Custom Inline Binding Programmatico)
    private var settingsSection: some View {
        Section(header: Text("Impostazioni")) {
            
            // 1. SWITCH PUSH NOTIFICATIONS (Sincronizzazione Asincrona con NotificationCenter)
            /// Costruisce un Binding esplicito personalizzato per intercettare il tocco dell'utente
            /// prima di mutare lo stato, permettendo di gestire i permessi di iOS a basso livello.
            Toggle(isOn: Binding(
                get: { viewModel.currentUser?.notificationsEnabled ?? false },
                set: { newValue in
                    viewModel.currentUser?.notificationsEnabled = newValue
                    
                    if newValue {
                        // Richiede formalmente l'autorizzazione al centro notifiche del dispositivo
                        NotificationManager.instance.requestAuthorization { granted in
                            if granted {
                                NotificationManager.instance.scheduleNotifications()
                            } else {
                                // Fallback UX: se l'utente rifiuta a livello di sistema, lo switch si spegne automaticamente
                                DispatchQueue.main.async {
                                    viewModel.currentUser?.notificationsEnabled = false
                                    viewModel.saveUser()
                                }
                            }
                        }
                        // Esegue la logica interna del ViewModel per sbloccare eventuali trofei legati alle notifiche
                        viewModel.requestNotificationPermission()
                    } else {
                        viewModel.notificationsEnabled = false
                        NotificationManager.instance.cancelNotifications() // Rimuove i trigger pendenti
                    }
                    viewModel.saveUser() // Serializza e scrive lo stato in UserDefaults
                }
            )) {
                Label("Promemoria Spese", systemImage: "bell.badge")
            }

            // 2. SWITCH BIOMETRICO (Face ID / Touch ID Protection)
            Toggle(isOn: Binding(
                get: { viewModel.useFaceID },
                set: {
                    viewModel.useFaceID = $0
                    viewModel.saveUser()
                }
            )) {
                Label("Proteggi con FaceID", systemImage: "faceid")
            }
            
            // 3. SELETTORE DEL TEMA (Interfaccia Grafica Condivisa)
            Picker(selection: Binding(
                get: { viewModel.appTheme },
                set: {
                    viewModel.appTheme = $0
                    viewModel.saveUser()
                }
            ), label: Label("Tema App", systemImage: "paintpalette")) {
                Text("Sistema").tag(0)
                Text("Chiaro").tag(1)
                Text("Scuro").tag(2)
            }
        }
    }
    
    // SECTION 4: Danger Zone (Distruzione e Reset dei Dati)
    private var dangerSection: some View {
        Section {
            Button(role: .destructive) {
                showDeleteAlert = true
            } label: {
                Label("Elimina tutti i dati", systemImage: "trash")
            }
        } footer: {
            Text("L'azione è irreversibile. Tutti i dati locali verranno cancellati.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}
