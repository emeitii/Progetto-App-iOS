//
//  AddTransactionView.swift
//  CashFlow
//
//  Scopo: Schermata di inserimento e registrazione dei movimenti finanziari.
//         Consente l'immissione di importi, la categorizzazione semantica e la
//         configurazione di logiche di automazione per transazioni ricorrenti.
//  Tecnologie: SwiftUI (Form, FocusState, SegmentedPicker, View Components, Alerts), Haptic Feedback.
//

import SwiftUI

/// Vista transazionale adibita alla cattura e validazione dei flussi economici in entrata o in uscita.
struct AddTransactionView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Inietta il ViewModel globale dell'applicazione come unica fonte di verità dei movimenti.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - Form States (Stati Privati del Form)
    
    @State private var title = ""
    @State private var amount = ""
    @State private var selectedType: TransactionType = .expense
    @State private var selectedCategory: Category = .general
    @State private var selectedRecurrence: Recurrence = .none
    @State private var date = Date()
    
    // MARK: - UI Control States
    
    /// Stato booleano che governa l'attivazione del banner di notifica di avvenuto salvataggio.
    @State private var showSuccessAlert = false
    
    /// Proprietà di Focus avanzata nativa di SwiftUI (`@FocusState`).
    /// Determina in tempo reale quale campo di testo ha la tastiera attiva sul dispositivo.
    @FocusState private var isInputActive: Bool
    
    // MARK: - View Body
    var body: some View {
        // Struttura a strati per implementare l'intercettazione dei gesti di dismiss della tastiera
        ZStack {
            Form {
                detailsSection       // 1. Dati anagrafici ed economici
                classificationSection // 2. Tipologia e Categoria merceologica
                schedulingSection     // 3. Datazione e Ciclicità temporale
                saveButtonSection     // 4. Bottone d'invio condizionale
            }
            /// Blocca lo scroll nativo del Form. Essendo i campi concentrati, mantiene l'interfaccia
            /// salda ed evita disallineamenti o sgradevoli effetti rimbalzo dello schermo (Aesthetic).
            .scrollDisabled(true)
            .navigationTitle("Aggiungi")
            
            // MARK: - Keyboard Dismiss Guardrail (UX Seamless)
            /// Se la tastiera è attiva (`isInputActive == true`), viene iniettato un velo invisibile a schermo completo.
            /// Un tocco in qualsiasi punto vuoto del modulo disattiva il focus e chiude la tastiera istantaneamente,
            /// senza congelare o intercettare i tocchi sui picker quando la tastiera è già chiusa.
            if isInputActive {
                Color.clear
                    .contentShape(Rectangle()) // Definisce l'intera area geometrica come sensibile al tocco
                    .onTapGesture {
                        isInputActive = false // Rilascia il focus e chiude la tastiera
                    }
            }
        }
        // MARK: - Feedback ed Eventi di Sistema
        
        // Alert contestuale di successo al completamento della registrazione
        .alert("Operazione Registrata", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { resetFields() }
        } message: {
            Text("La transazione è stata aggiunta correttamente.")
        }
        .onAppear {
            /// Soluzione UX avanzata: configura il motore UIKit sottostante per nascondere
            /// la tastiera non appena l'utente effettua un movimento di trascinamento (drag) sul form.
            UIScrollView.appearance().keyboardDismissMode = .onDrag
        }
    }
}

// MARK: - View Extensions (Scomposizione Modulare dell'Interfaccia)
extension AddTransactionView {
    
    // SECTION 1: Informazioni descrittive e numeriche
    private var detailsSection: some View {
        Section(header: Text("Dettagli Operazione")) {
            // Campo di testo per il titolo causale
            TextField("Titolo (es. Affitto, Spesa...)", text: $title)
                .focused($isInputActive) // Agganciato al gestore del focus globale
            
            HStack {
                Text("Importo")
                Spacer()
                // Input numerico ottimizzato
                TextField("0,00", text: $amount)
                    .keyboardType(.decimalPad) // Forza l'apertura del tastierino numerico con virgola di iOS
                    .multilineTextAlignment(.trailing) // Allinea le cifre a destra, imitando la contabilità classica
                    .bold()
                    .focused($isInputActive)
            }
        }
    }
    
    // SECTION 2: Smistamento e categorizzazione semantica
    private var classificationSection: some View {
        Section(header: Text("Classificazione")) {
            // Selettore orizzontale a segmenti per una selezione binaria ultra-rapida (Uscita / Entrata)
            Picker("Tipo", selection: $selectedType) {
                Text("Uscita").tag(TransactionType.expense)
                Text("Entrata").tag(TransactionType.income)
            }
            .pickerStyle(SegmentedPickerStyle())
            
            // Menu a cascata (MenuPickerStyle standard) popolato dinamicamente dall'Enum Category
            Picker("Categoria", selection: $selectedCategory) {
                ForEach(Category.allCases) { category in
                    Label(category.rawValue, systemImage: category.icon)
                        .tag(category) // Associa l'oggetto enum reale come tag di selezione
                }
            }
        }
    }
    
    // SECTION 3: Cronologia e impostazioni di automazione
    private var schedulingSection: some View {
        Section(header: Text("Data e Ricorrenza")) {
            // Calendario compatto per retrodatare o postdatare la transazione
            DatePicker("Data", selection: $date, displayedComponents: .date)
            
            // Picker per attivare i motori di calcolo automatico degli abbonamenti (Ricorrenze)
            Picker("Ricorrenza", selection: $selectedRecurrence) {
                ForEach(Recurrence.allCases, id: \.self) { rec in
                    Text(rec.rawValue).tag(rec)
                }
            }
        }
    }
    
    // SECTION 4: Bottone di persistenza dati
    private var saveButtonSection: some View {
        Section {
            Button(action: saveAction) {
                Text("Registra Movimento")
                    .frame(maxWidth: .infinity)
                    .bold()
                    .foregroundColor(.white)
            }
            /// Dinamismo estetico: lo sfondo della riga passa a Grigio se il modulo non è valido,
            /// o diventa Blu di sistema quando i dati sono pronti per essere registrati.
            .listRowBackground(isFormInvalid ? Color.gray : Color.blue)
            .disabled(isFormInvalid) // Disabilita l'interazione per prevenire record vuoti nel database
        }
    }
    
    // MARK: - Logic & Helpers (Ingegnerizzazione dei Dati)
    
    /// Proprietà computata di validazione: restituisce true se i campi minimi obbligatori sono incompleti.
    private var isFormInvalid: Bool {
        title.isEmpty || amount.amountViewCleaning().isEmpty
    }
    
    /// Azione di elaborazione e inserimento del movimento finanziario.
    private func saveAction() {
        // Normalizzazione della stringa numerica: converte la virgola europea nel punto anglosassone per permettere il casting a Double
        let cleanAmount = amount.replacingOccurrences(of: ",", with: ".")
        guard let amountDouble = Double(cleanAmount) else { return }
        
        // Iniezione e mappatura dei dati all'interno del costruttore del Modello nativo Transaction
        let newTx = Transaction(
            title: title,
            amount: amountDouble,
            date: date,
            type: selectedType,
            category: selectedCategory,
            recurrence: selectedRecurrence,
            isAutomated: false,
            lastGeneratedDate: nil
        )
        
        // Inserimento in testa (indice 0) per mostrare immediatamente il movimento come primo elemento nelle liste storiche
        viewModel.transactions.insert(newTx, at: 0)
        
        // Triggera immediatamente il motore di scansione delle ricorrenze per verificare se l'azione sblocca eventi futuri
        viewModel.processRecurrentTransactions()
        
        // MARK: - Haptic Feedback (UX Sensoriale)
        /// Attiva il motorino di vibrazione interno dell'iPhone (Taptic Engine).
        /// Genera una doppia micro-pulsazione di successo, dando all'utente una conferma fisica dell'avvenuta operazione.
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        
        showSuccessAlert = true // Mostra il feedback visivo finale
    }
    
    /// Pulisce completamente lo stato della schermata ripristinando le impostazioni standard di fabbrica.
    private func resetFields() {
        title = ""
        amount = ""
        date = Date()
        selectedType = .expense
        selectedCategory = .general
        selectedRecurrence = .none
        isInputActive = false
    }
}

// MARK: - String Extension Helper
private extension String {
    /// Rimuove spazi e caratteri invisibili per una validazione stringente del testo.
    func amountViewCleaning() -> String {
        self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
