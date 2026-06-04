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
        viewModel.transactions.filter { tx in
            let isRecurring = tx.recurrence != .none && !tx.isAutomated
            let matchesSearch = searchText.isEmpty || tx.title.localizedCaseInsensitiveContains(searchText)
            let matchesType = selectedTypeFilter == "Tutti" || (selectedTypeFilter == "Entrate" && tx.type == .income) || (selectedTypeFilter == "Uscite" && tx.type == .expense)
            let matchesCategory = selectedCategoryFilter == nil || tx.category == selectedCategoryFilter
            let matchesRecurrence = selectedRecurrenceFilter == nil || tx.recurrence == selectedRecurrenceFilter
            
            return isRecurring && matchesSearch && matchesType && matchesCategory && matchesRecurrence
        }
    }
    
    // MARK: - Body Principale
    
    var body: some View {
        VStack(spacing: 0) {
            displayModePicker
            
            // NUOVA BARRA DI RICERCA + FILTRO
            HStack(spacing: 12) {
                // Barra di ricerca manuale
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Cerca...", text: $searchText)
                        .submitLabel(.search)
                    
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(8)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(10)
                
                // Tasto Filtro posizionato a destra della barra
                filterMenu
            }
            .padding(.horizontal)
            .padding(.bottom, 10)
            .background(Color(UIColor.systemGroupedBackground))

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
            // Contenuto logico originale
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
                selectedRecurrenceFilter = nil
                searchText = ""
            } label: {
                Label("Reset Filtri", systemImage: "arrow.counterclockwise")
            }
        } label: {
            // Nuova Estetica: Cerchio bianco con Logo
            let isFilterActive = selectedTypeFilter != "Tutti" || selectedCategoryFilter != nil || selectedRecurrenceFilter != nil
            
            ZStack {
                Circle()
                    .fill(Color(UIColor.secondarySystemGroupedBackground))
                    .frame(width: 40, height: 40)
                    //.shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                
                Image(systemName: isFilterActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.blue)
            }
        }
    }

    private var emptyStateRecurring: some View {
        VStack(spacing: 20) {
            // Icona più grande e stilizzata per l'empty state
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 40))
                    .foregroundColor(.secondary)
            }
            
            Text("Nessun abbonamento attivo")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("I tuoi piani ricorrenti appariranno qui.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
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
