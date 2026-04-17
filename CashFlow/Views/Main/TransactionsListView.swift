import SwiftUI

struct TransactionsListView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    @State private var searchText = ""
    @State private var selectedTypeFilter: String = "Tutti"
    @State private var selectedCategoryFilter: Category? = nil
    @State private var selectedRecurrenceFilter: Recurrence? = nil // Filtro ricorrenza
    @State private var displayMode: DisplayMode = .all
    
    enum DisplayMode: String, CaseIterable {
        case all = "Storico"
        case recurring = "Abbonamenti"
    }
    
    let typeOptions = ["Tutti", "Entrate", "Uscite"]
    
    // MARK: - Proprietà Calcolate (Logica di Filtro)
    
    var filteredTransactions: [Transaction] {
        viewModel.transactions.filter { tx in
            let matchesSearch = searchText.isEmpty || tx.title.localizedCaseInsensitiveContains(searchText) || tx.category.rawValue.localizedCaseInsensitiveContains(searchText)
            let matchesType = selectedTypeFilter == "Tutti" || (selectedTypeFilter == "Entrate" && tx.type == .income) || (selectedTypeFilter == "Uscite" && tx.type == .expense)
            let matchesCategory = selectedCategoryFilter == nil || tx.category == selectedCategoryFilter
            return matchesSearch && matchesType && matchesCategory
        }
    }
    
    var activeRecurring: [Transaction] {
        viewModel.transactions.filter { $0.recurrence != .none && !$0.isAutomated }
    }
    
    // MARK: - Body Principale
    
    var body: some View {
        VStack(spacing: 0) {
            displayModePicker
            
            List {
                if displayMode == .all {
                    historySection
                } else {
                    recurringSection
                }
            }
            .listStyle(.plain)
            .background(Color(UIColor.systemGroupedBackground))
        }
        .navigationTitle("Movimenti")
        .searchable(text: $searchText, prompt: "Cerca...")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if displayMode == .all { filterMenu }
            }
        }
    }
    
    // MARK: - Sottoviste
    
    private var displayModePicker: some View {
        Picker("Visualizzazione", selection: $displayMode) {
            ForEach(DisplayMode.allCases, id: \.self) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding()
        .background(Color(UIColor.systemGroupedBackground))
    }
    
    private var historySection: some View {
        Group {
            if filteredTransactions.isEmpty {
                EmptyStateView() // Usiamo il componente centralizzato creato per la Home
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            } else {
                Section(header: Text(selectedCategoryFilter == nil ? "Tutte le operazioni" : "Filtro: \(selectedCategoryFilter!.rawValue)").padding(.leading, -1)) {
                    ForEach(filteredTransactions) { tx in
                        TransactionRow(transaction: tx, viewModel: viewModel)
                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    .onDelete(perform: deleteTransaction)
                }
            }
        }
    }
    
    private var recurringSection: some View {
        Group {
            if activeRecurring.isEmpty {
                emptyStateRecurring
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            } else {
                Section(header: Text("Piani attivi").padding(.leading, -1)) {
                    ForEach(activeRecurring) { tx in
                        TransactionRow(transaction: tx, viewModel: viewModel)
                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    .onDelete(perform: stopRecurringPlan)
                }
            }
        }
    }
    
    // MARK: - Componenti UI
    
    private var filterMenu: some View {
        Menu {
            Menu("Tipo") {
                Picker("Tipo", selection: $selectedTypeFilter) {
                    ForEach(typeOptions, id: \.self) { opt in Text(opt).tag(opt) }
                }
            }
            Menu("Categoria") {
                Button("Tutte le Categorie") { selectedCategoryFilter = nil }
                Divider()
                ForEach(Category.allCases) { category in
                    Button(action: { selectedCategoryFilter = category }) {
                        Label(category.rawValue, systemImage: category.icon)
                    }
                }
            }
            Menu("Ricorrenza") {
                            Button("Tutte le frequenze") { selectedRecurrenceFilter = nil }
                            Divider()
                            ForEach(Recurrence.allCases, id: \.self) { rec in
                                if rec != .none {
                                    Button(rec.rawValue) { selectedRecurrenceFilter = rec }
                                }
                            }
                        }
            Divider()
            Button(role: .destructive) {
                selectedTypeFilter = "Tutti"
                selectedCategoryFilter = nil
                searchText = ""
            } label: {
                Label("Reset Filtri", systemImage: "arrow.counterclockwise")
            }
        } label: {
            Image(systemName: selectedTypeFilter == "Tutti" && selectedCategoryFilter == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                .foregroundColor(.blue)
        }
    }
    
    private var emptyStateRecurring: some View {
        VStack(spacing: 15) {
            Image(systemName: "arrow.triangle.2.circlepath").font(.system(size: 50)).foregroundColor(.secondary)
            Text("Nessun abbonamento attivo").font(.headline)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }
    
    // MARK: - Azioni
    
    private func deleteTransaction(at offsets: IndexSet) {
        viewModel.deleteTransaction(at: offsets)
    }
    
    private func stopRecurringPlan(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let idToModify = activeRecurring[index].id
                if let globalIndex = viewModel.transactions.firstIndex(where: { $0.id == idToModify }) {
                    viewModel.transactions[globalIndex].recurrence = .none
                }
            }
        }
    }
}
