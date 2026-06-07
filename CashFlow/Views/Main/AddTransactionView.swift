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
    
    @State private var showSuccessAlert = false
    @FocusState private var isInputActive: Bool
    
    var body: some View {
        // Usiamo lo ZStack per sovrapporre un'area di intercettazione invisibile solo quando serve
        ZStack {
            Form {
                detailsSection
                classificationSection
                schedulingSection
                saveButtonSection
            }
            .scrollDisabled(true)
            .navigationTitle("Aggiungi")
            
            // Questo "velo" invisibile appare SOLO quando la tastiera è attiva.
            // Permette di chiudere la tastiera con un tocco singolo e immediato,
            // senza interferire con i Picker quando la tastiera è già chiusa.
            if isInputActive {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isInputActive = false
                    }
            }
        }
        .alert("Operazione Registrata", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { resetFields() }
        } message: {
            Text("La transazione è stata aggiunta correttamente.")
        }
        .onAppear {
            // La soluzione più fluida su iOS: chiudi mentre trascini
            UIScrollView.appearance().keyboardDismissMode = .onDrag
        }
    }
    
    // MARK: - Sottoviste
    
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
            // Non mettiamo il focus qui, così i picker restano reattivi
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
    
    // MARK: - Logic & Helpers (Invariati)
    private var isFormInvalid: Bool { title.isEmpty || amount.isEmpty }
    
    private func saveAction() {
        let cleanAmount = amount.replacingOccurrences(of: ",", with: ".")
        guard let amountDouble = Double(cleanAmount) else { return }
        let newTx = Transaction(title: title, amount: amountDouble, date: date, type: selectedType, category: selectedCategory, recurrence: selectedRecurrence, isAutomated: false, lastGeneratedDate: nil)
        viewModel.transactions.insert(newTx, at: 0)
        viewModel.processRecurrentTransactions()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        showSuccessAlert = true
    }
    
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
