import SwiftUI

struct SummaryCard: View {
    let title: String
    let value: Double
    let color: Color
    let viewModel: CashFlowViewModel // Serve per usare il formatCurrency
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.caption2)
                .bold()
                .foregroundColor(.secondary)
            
            // Qui usiamo il valore passato direttamente
            Text(viewModel.formatCurrency(value))
                .font(.system(.headline, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
