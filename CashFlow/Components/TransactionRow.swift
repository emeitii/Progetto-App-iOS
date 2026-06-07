//
//  TransactionRow.swift
//  CashFlow
//
//  Scopo: Componente visivo riutilizzabile che rappresenta la singola riga di una transazione.
//         Mostra in modo ordinato l'icona della categoria, il titolo, la data, i badge
//         di ricorrenza e l'importo (colorato o formattato dinamicamente).
//  Tecnologie: SwiftUI (HStack, VStack, ZStack, badge condizionali), Foundation (DateFormatter).
//

import SwiftUI

/// Cella personalizzata (Row View) progettata per elencare i movimenti finanziari.
/// Gestisce autonomamente la formattazione temporale e l'adattamento grafico in base al tipo di flusso (Entrata/Uscita).
struct TransactionRow: View {
    
    // MARK: - Properties (Input Dependencies)
    
    /// Il modello della transazione da rappresentare visivamente.
    let transaction: Transaction
    
    /// Riferimento al ViewModel per l'accesso ai metodi di utilità come la formattazione della valuta.
    let viewModel: CashFlowViewModel
    
    // MARK: - Local Utility (Date Formatter)
    
    /// Formattatore di date configurato localmente per convertire l'oggetto `Date` in una stringa leggibile.
    /// Utilizza lo stile `.medium` (es. "7 giu 2026") e imposta la localizzazione forzata in italiano (`it_IT`).
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "it_IT")
        return formatter
    }
    
    // MARK: - View Body
    var body: some View {
        HStack(spacing: 12) { // Disposizione orizzontale principale con spaziatura bilanciata
            
            // SECTION 1: Icona della Categoria Cerchiata (ZStack)
            /// Genera un cerchio di sfondo con opacità ridotta (10%) e un'icona SF Symbol centrale.
            /// Il colore passa dinamicamente a Verde se è un'entrata o Rosso se è un'uscita.
            ZStack {
                Circle()
                    .fill(transaction.type == .income ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: transaction.category.icon)
                    .foregroundColor(transaction.type == .income ? .green : .red)
                    .font(.system(size: 18))
            }
            
            // SECTION 2: Informazioni Testuali Principali (VStack di sinistra)
            VStack(alignment: .leading, spacing: 2) {
                // Titolo del movimento con limite a una sola riga per evitare troncamenti disordinati del layout
                Text(transaction.title)
                    .font(.body)
                    .bold()
                    .lineLimit(1)
                
                // Data formattata in formato testuale esteso
                Text(dateFormatter.string(from: transaction.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Elemento di spaziatura flessibile: spinge i blocchi successivi verso il margine destro della cella
            Spacer()
            
            // SECTION 3: Dati Economici e Badge (VStack di destra aligned to trailing)
            VStack(alignment: .trailing, spacing: 4) {
                
                // Importo Monetario con prefisso dinamico (+ o -) in base al tipo di flusso
                Text("\(transaction.type == .income ? "+" : "-") \(viewModel.formatCurrency(transaction.amount))")
                    .font(.body)
                    .bold()
                    .foregroundColor(.primary)
                
                // Contenitore orizzontale dei Badge informativi (Tag)
                HStack(spacing: 4) {
                    
                    // Badge condizionale per la Ricorrenza (appare solo se il movimento è ripetitivo)
                    if transaction.recurrence != .none {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.triangle.2.circlepath") // Icona di sincronizzazione / loop
                                .font(.system(size: 8))
                                .foregroundColor(.blue)
                            Text(transaction.recurrence.rawValue)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.blue)
                        }
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1)) // Sfondo azzurrato protettivo
                        .cornerRadius(4)
                    }
                    
                    // Badge standard della Categoria Merceologica
                    Text(transaction.category.rawValue)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.1)) // Sfondo grigio neutro di sistema
                        .cornerRadius(4)
                }
            }
        }
        // MARK: - Modificatori di Layout, Contenitore ed Estetica (Aesthetic Row)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        
        /// Sfondo grigio/bianco secondario raggruppato.
        /// Isola la cella rendendola visivamente fluttuante ed elegante rispetto allo sfondo di base dell'app.
        .background(Color(UIColor.secondarySystemGroupedBackground))
        
        /// Curve smussate (12pt) in linea con il linguaggio visivo delle SummaryCard precedenti.
        .cornerRadius(12)
        
        /// Aggiunge un margine orizzontale esterno per staccare i bordi della riga dai limiti fisici dello schermo.
        .padding(.horizontal)
    }
}
