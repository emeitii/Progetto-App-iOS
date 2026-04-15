import SwiftUI

struct AddTransactionView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - Form States
    @State private var title = ""
    @State private var amount = ""
    @State private var selectedType: TransactionType = .expense
    @State private var selectedCategory: Category = .general
    @State private var selectedRecurrence: Recurrence = .none
    @State private var date = Date()
    @State private var note = ""
    
    @State private var showSuccessAlert = false
    @FocusState private var isInputActive: Bool
    
    var body: some View {
        Form {
            detailsSection
            
            classificationSection
            
            schedulingSection
            
            saveButtonSection
        }
        .navigationTitle("Aggiungi")
        .toolbar {
            keyboardToolbar
        }
        .alert("Operazione Registrata", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { resetFields() }
        } message: {
            Text("La transazione è stata aggiunta correttamente.")
        }
    }
    
    // MARK: - Sottoviste (UI Sections)
    
    private var detailsSection: some View {
        Section(header: Text("Dettagli Operazione")) {
            TextField("Titolo (es. Affitto, Spesa...)", text: $title)
                .focused($isInputActive)
            
            HStack {
                Text("Importo")
                Spacer()
                TextField("0,00", text: $amount)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .bold()
                    .focused($isInputActive)
            }
        }
    }
    
    private var classificationSection: some View {
        Section(header: Text("Classificazione")) {
            Picker("Tipo", selection: $selectedType) {
                Text("Uscita").tag(TransactionType.expense)
                Text("Entrata").tag(TransactionType.income)
            }
            .pickerStyle(SegmentedPickerStyle())
            
            Picker("Categoria", selection: $selectedCategory) {
                ForEach(Category.allCases) { category in
                    Label(category.rawValue, systemImage: category.icon).tag(category)
                }
            }
        }
    }
    
    private var schedulingSection: some View {
        Section(header: Text("Data e Ricorrenza")) {
            DatePicker("Data", selection: $date, displayedComponents: .date)
            
            Picker("Ricorrenza", selection: $selectedRecurrence) {
                ForEach(Recurrence.allCases, id: \.self) { rec in
                    Text(rec.rawValue).tag(rec)
                }
            }
        }
    }
    
    private var saveButtonSection: some View {
        Section {
            Button(action: saveAction) {
                Text("Registra Movimento")
                    .frame(maxWidth: .infinity)
                    .bold()
                    .foregroundColor(.white)
            }
            .listRowBackground(isFormInvalid ? Color.gray : Color.blue)
            .disabled(isFormInvalid)
        }
    }
    
    private var keyboardToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Fine") {
                isInputActive = false
            }
        }
    }
    
    // MARK: - Logic & Helpers
    
    private var isFormInvalid: Bool {
        title.isEmpty || amount.isEmpty
    }
    
    private func saveAction() {
        // Pulizia dell'importo per gestire virgole e punti
        let cleanAmount = amount.replacingOccurrences(of: ",", with: ".")
        guard let amountDouble = Double(cleanAmount) else { return }
        
        let newTx = Transaction(
            title: title,
            amount: amountDouble,
            date: date,
            type: selectedType,
            category: selectedCategory,
            note: note.isEmpty ? nil : note,
            recurrence: selectedRecurrence,
            isAutomated: false,
            lastGeneratedDate: nil
        )
        
        // Inserimento tramite ViewModel
        viewModel.transactions.insert(newTx, at: 0)
        viewModel.processRecurrentTransactions()
        
        // Feedback aptico (vibrazione leggera)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        showSuccessAlert = true
    }
    
    private func resetFields() {
        title = ""
        amount = ""
        date = Date()
        selectedRecurrence = .none
        isInputActive = false
    }
}
