//
//  LoginView.swift
//  CashFlow
//
//  Scopo: Schermata principale di autenticazione (Login). Gestisce l'accesso standard
//         tramite credenziali (Email/Password) e l'accesso rapido biometrico (FaceID),
//         garantendo la massima sicurezza dei dati finanziari locali dell'utente.
//  Tecnologie: SwiftUI (ZStack, ViewBuilder, EnvironmentObject, State), Biometrics (LocalAuthentication).
//

import SwiftUI

/// Vista dedicata all'autenticazione dell'utente per l'accesso protetto all'applicazione.
struct LoginView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Inietta il ViewModel globale dell'applicazione come oggetto d'ambiente.
    /// Consente alla vista di richiamare i metodi centralizzati di login, sblocco biometrico e cancellazione dati.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - Local States (Stati Privati della View)
    
    /// Memorizza temporaneamente la stringa digitata nel campo Email.
    @State private var email = ""
    
    /// Memorizza temporaneamente la stringa digitata nel campo Password.
    @State private var password = ""
    
    /// Controlla la visibilità del messaggio di errore contestuale in caso di credenziali non valide.
    @State private var showError = false
    
    // MARK: - View Body
    var body: some View {
        ZStack {
            // Sfondo adattivo nativo di iOS (Rispetta Light e Dark Mode dell'intero sistema operativo)
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea() // Estende il colore oltre i limiti della Safe Area per un look immersivo
            
            VStack(spacing: 35) {
                Spacer()
                
                // 1. Sezione Header (Icona dello scudo e messaggi di benvenuto)
                headerSection
                
                // 2. Form di Inserimento Credenziali
                VStack(spacing: 20) {
                    // Campo Email standard con disattivazione del maiuscolo automatico
                    customField(placeholder: "Email", text: $email, icon: "envelope.fill", isSecure: false)
                    
                    // Campo Password oscurato nativamente per la sicurezza visiva dell'utente
                    customField(placeholder: "Password", text: $password, icon: "lock.fill", isSecure: true)
                    
                    // Messaggio di errore condizionale (Inline Feedback UX)
                    if showError {
                        Text("Dati errati o utente non trovato")
                            .foregroundColor(.red)
                            .font(.subheadline)
                            .padding(.top, 5)
                    }
                }
                .padding(.horizontal, 25)
                
                // 3. Sezione Azioni e Pulsanti di Interazione (CTA)
                VStack(spacing: 18) {
                    
                    // Pulsante di Accesso Manuale Standard
                    Button(action: {
                        // Delega la verifica delle credenziali alla logica di business nel ViewModel
                        let success = viewModel.loginUser(email: email, password: password)
                        if !success {
                            showError = true // Attiva il feedback visivo di errore
                        }
                    }) {
                        Text("Accedi")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity) // Rende il pulsante cliccabile a tutta larghezza
                            .padding(.vertical, 16)
                            .background(Color.blue)
                            .clipShape(Capsule()) // Forma a capsula moderna in linea con le ultime linee guida Apple
                            .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5) // Ombra colorata premium
                    }
                    
                    // Pulsante di Accesso Rapido Biometrico (FaceID / TouchID)
                    /// Compare dinamicamente a schermo solo ed esclusivamente se l'utente ha precedentemente abilitato l'opzione nelle impostazioni.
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
                
                // 4. Bottone di Ripristino di Emergenza (Discreto e minimale)
                /// Posizionato in fondo alla gerarchia visiva per evitare tocchi accidentali devastanti.
                Button("Resetta tutto") {
                    viewModel.deleteFullAccount()
                }
                .font(.caption2)
                .foregroundColor(.secondary.opacity(0.6)) // Opacità ridotta al 60% per renderlo volutamente poco invasivo
                .padding(.bottom, 10)
            }
        }
        // MARK: - Lifecycle Hooks
        .onAppear {
            // All'apertura della schermata, se il FaceID è attivo, l'app avvia istantaneamente
            // la scansione del volto senza costringere l'utente a premere pulsanti (Frictionless UX).
            if viewModel.useFaceID {
                viewModel.authenticateWithBiometrics()
            }
        }
    }
    
    // MARK: - Subviews Estratte (Subsections)
    
    /// Sotto-vista privata che compone l'identità grafica della schermata di Login.
    /// Utilizza cerchi concentrici trasparenti e icone di sistema per trasmettere stabilità e protezione.
    private var headerSection: some View {
        VStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1)) // Sfondo azzurro etereo (10% opacità)
                    .frame(width: 120, height: 120)
                
                Image(systemName: "lock.shield.fill") // Icona dello scudo di sicurezza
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
    
    // MARK: - ViewBuilder Factory Components
    
    /// Factory metod che genera dinamicamente campi di input coerenti ed eleganti.
    /// L'annotazione `@ViewBuilder` permette di utilizzare costrutti condizionali logici all'interno del codice di layout.
    /// - Parameters:
    ///   - placeholder: Il testo di suggerimento all'interno del campo vuoto.
    ///   - text: Binding bidirezionale collegato allo stato privato della vista.
    ///   - icon: Nome dello SF Symbol da inserire come prefisso visivo.
    ///   - isSecure: Se impostato su `true`, maschera i caratteri digitati (perfetto per le password).
    @ViewBuilder
    private func customField(placeholder: String, text: Binding<String>, icon: String, isSecure: Bool) -> some View {
        HStack(spacing: 15) {
            // Icona identificativa del campo (Email o Lucchetto)
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 25)
            
            // Smistamento logico tra campo di testo in chiaro o protetto
            if isSecure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
                    .autocapitalization(.none) // Impedisce a iOS di forzare la prima lettera in maiuscolo (cruciale per le email)
            }
        }
        // Design del contenitore del campo
        .padding(.vertical, 15)
        .padding(.horizontal, 20)
        .background(Color(UIColor.secondarySystemGroupedBackground)) // Colore di sfondo adattivo per i form
        .clipShape(RoundedRectangle(cornerRadius: 15)) // Angoli arrotondati generosi (15pt) per un look morbido
        .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2) // Micro-ombra protettiva anti-appiattimento
    }
}
