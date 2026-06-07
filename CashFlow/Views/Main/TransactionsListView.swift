//
//  TransactionsListView.swift
//  CashFlow
//
//  Scopo: Schermata di visualizzazione e gestione avanzata dei movimenti finanziari.
//         Funge da centro di controllo per lo storico completo e per i piani di abbonamento.
//         Sfrutta filtri combinatori (Tipo, Categoria, Frequenza) e ricerca testuale in tempo reale.
//  Tecnologie: SwiftUI (List, Menu, Segmented Picker, Custom Search Bar), Data Filtering, Gestione Mutabilità.
//

import SwiftUI

/// Vista logica dedicata all'ispezione, al filtraggio granulare e alla rimozione dei record finanziari.
struct TransactionsListView: View {
    
    // MARK: - Properties & Global States (MVVM)
    
    /// Sorgente di verità globale per l'accesso e la mutazione dell'array delle transazioni.
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    // MARK: - Local States (Stati di Filtraggio e UI)
    
    /// Stringa legata alla barra di ricerca per il matching parziale dei titoli o delle categorie.
    @State private var searchText = ""
    
    /// Filtro primario per lo smistamento del flusso finanziario ("Tutti", "Entrate", "Uscite").
    @State private var selectedTypeFilter: String = "Tutti"
    
    /// Filtro opzionale basato sull'Enum delle categorie merceologiche. Se `nil`, non applica restrizioni.
    @State private var selectedCategoryFilter: Category? = nil
    
    /// Filtro opzionale per isolare specifiche scadenze temporali (es. mensile, annuale).
    @State private var selectedRecurrenceFilter: Recurrence? = nil
    
    /// Stato di visualizzazione che determina lo sdoppiamento della vista tra archivio generale e abbonamenti attivi.
    @State private var displayMode: DisplayMode = .all
    
    // MARK: - Enums & Static Options
    
    /// Modalità operative della schermata per segmentare l'esperienza d'uso.
    enum DisplayMode: String, CaseIterable {
        case all = "Storico"
        case recurring = "Abbonamenti"
    }
    
    /// Opzioni testuali per il selettore del tipo di movimento.
    let typeOptions = ["Tutti", "Entrate", "Uscite"]
    
    // MARK: - Data Pipelines (Proprietà Computate di Filtraggio)
    
    /// Pipeline adibita al filtraggio dello Storico Generale.
    /// Esegue operazioni logiche cumulative non distruttive sull'array principale.
    var filteredTransactions: [Transaction] {
        viewModel.transactions.filter { tx in
            let matchesSearch = searchText.isEmpty ||
                                tx.title.localizedCaseInsensitiveContains(searchText) ||
                                tx.category.rawValue.localizedCaseInsensitiveContains(searchText)
            
            let matchesType = selectedTypeFilter == "Tutti" ||
                              (selectedTypeFilter == "Entrate" && tx.type == .income) ||
                              (selectedTypeFilter == "Uscite" && tx.type == .expense)
            
            let matchesCategory = selectedCategoryFilter == nil || tx.category == selectedCategoryFilter
            
            return matchesSearch && matchesType && matchesCategory
        }
    }
    
    /// Pipeline adibita al filtraggio della sezione Abbonamenti e Piani Ricorrenti.
    /// Isola i movimenti ciclici escludendo i record generati in automatico dal sistema per evitare duplicazioni visive.
    var activeRecurring: [Transaction] {
        viewModel.transactions.filter { tx in
            let isRecurring = tx.recurrence != .none && !tx.isAutomated
            let matchesSearch = searchText.isEmpty || tx.title.localizedCaseInsensitiveContains(searchText)
            let matchesType = selectedTypeFilter == "Tutti" ||
                              (selectedTypeFilter == "Entrate" && tx.type == .income) ||
                              (selectedTypeFilter == "Uscite" && tx.type == .expense)
            
            let matchesCategory = selectedCategoryFilter == nil || tx.category == selectedCategoryFilter
            let matchesRecurrence = selectedRecurrenceFilter == nil || tx.recurrence == selectedRecurrenceFilter
            
            return isRecurring && matchesSearch && matchesType && matchesCategory && matchesRecurrence
        }
    }
    
    // MARK: - View Body
    var body: some View {
        VStack(spacing: 0) {
            // Selettore della modalità operativa superiore (Storico vs Abbonamenti)
            displayModePicker
            
            // Barra di Ricerca Personalizzata e Menu dei Filtri contestuali
            HStack(spacing: 12) {
                searchFieldContainer
                filterMenu // Pulsante circolare dinamico (Aesthetic)
            }
            .padding(.horizontal)
            .padding(.bottom, 10)
            .background(Color(UIColor.systemGroupedBackground))

            // Lista di visualizzazione dei dati normalizzati
            List {
                if displayMode == .all {
                    historySection
                } else {
                    recurringSection
                }
            }
            .listStyle(.plain) // Rimuove i margini predefiniti delle liste di iOS per un design edge-to-edge pulito
            .background(Color(UIColor.systemGroupedBackground))
        }
        .navigationTitle("Movimenti")
    }
}

// MARK: - View Extensions (Scomposizione Modulare del Layout)
extension TransactionsListView {
    
    /// Selettore a segmenti nativo per lo switch rapido della modalità di visualizzazione.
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
    
    /// Campo di inserimento testuale per la ricerca con pulsante di cancellazione rapida (Clear Button).
    private var searchFieldContainer: some View {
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
    }
    
    /// Sezione contenente la lista dei movimenti storici filtrati. Supporta la cancellazione tramite Swipe.
    private var historySection: some View {
        Group {
            if filteredTransactions.isEmpty {
                EmptyStateView()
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
                    .onDelete(perform: deleteTransaction) // Abilita lo swipe-to-delete nativo di iOS
                }
            }
        }
    }
    
    /// Sezione contenente i piani d'abbonamento attivi. Lo swipe permette di interrompere la ricorrenza del piano.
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
                    .onDelete(perform: stopRecurringPlan) // Interrompe il piano di ricorsione
                }
            }
        }
    }
    
    /// Menu contestuale nidificato (`UIMenu` nativo) per la gestione avanzata dei filtri incrociati.
    private var filterMenu: some View {
        Menu {
            // Sotto-menu 1: Selezione del Tipo (Entrate/Uscite)
            Menu("Tipo") {
                Picker("Tipo", selection: $selectedTypeFilter) {
                    ForEach(typeOptions, id: \.self) { opt in Text(opt).tag(opt) }
                }
            }
            // Sotto-menu 2: Selezione della Categoria
            Menu("Categoria") {
                Button("Tutte le Categorie") { selectedCategoryFilter = nil }
                Divider()
                ForEach(Category.allCases) { category in
                    Button(action: { selectedCategoryFilter = category }) {
                        Label(category.rawValue, systemImage: category.icon)
                    }
                }
            }
            // Sotto-menu 3: Selezione della Frequenza Temporale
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
            
            // Pulsante Distruttivo di Reset Totale dei Filtri applicati
            Button(role: .destructive) {
                selectedTypeFilter = "Tutti"
                selectedCategoryFilter = nil
                selectedRecurrenceFilter = nil
                searchText = ""
            } label: {
                Label("Reset Filtri", systemImage: "arrow.counterclockwise")
            }
        } label: {
            // UI Alternativa reattiva: cambia icona e riempimento se almeno un filtro è attivo
            let isFilterActive = selectedTypeFilter != "Tutti" || selectedCategoryFilter != nil || selectedRecurrenceFilter != nil
            
            ZStack {
                Circle()
                    .fill(Color(UIColor.secondarySystemGroupedBackground))
                    .frame(width: 40, height: 40)
                
                Image(systemName: isFilterActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.blue)
            }
        }
    }

    /// Vista placeholder specifica per l'assenza di piani ricorrenti nell'app.
    private var emptyStateRecurring: some View {
        VStack(spacing: 20) {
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
    
    // MARK: - Controller Actions (Interazione con la Business Logic)
    
    /// Rimuove definitivamente una transazione storica dal database locale tramite il ViewModel.
    private func deleteTransaction(at offsets: IndexSet) {
        viewModel.deleteTransaction(at: offsets)
    }
    
    /// Interrompe un piano ricorrente (Abbonamento) senza eliminare lo storico dei pagamenti passati.
    /// Trasforma la proprietà `recurrence` del movimento originale in `.none` all'interno di un blocco animato.
    private func stopRecurringPlan(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let idToModify = activeRecurring[index].id
                // Trova l'indice assoluto all'interno dell'array globale per preservare l'integrità dei dati
                if let globalIndex = viewModel.transactions.firstIndex(where: { $0.id == idToModify }) {
                    viewModel.transactions[globalIndex].recurrence = .none
                }
            }
        }
    }
}
