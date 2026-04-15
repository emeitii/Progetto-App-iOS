import SwiftUI

struct TrophyRow: View {
    let trophy: Trophy
    let currentValue: Int
    let progress: Double
    let isUnlocked: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // 1. Icona Badge
            badgeIcon
            
            // 2. Info e Progresso
            VStack(alignment: .leading, spacing: 6) {
                Text(trophy.title)
                    .font(.headline)
                    .foregroundColor(isUnlocked ? .primary : .secondary)
                
                Text(trophy.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                if !isUnlocked {
                    progressTracker
                }
            }
            
            Spacer()
            
            // 3. Status di sblocco
            if isUnlocked {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                    .transition(.scale) // Piccola animazione se si sblocca live
            }
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Sotto-componenti UI
    
    private var badgeIcon: some View {
        ZStack {
            Circle()
                .fill(isUnlocked ? Color.yellow.opacity(0.15) : Color.secondary.opacity(0.1))
                .frame(width: 56, height: 56)
            
            Image(systemName: trophy.icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(isUnlocked ? .yellow : .secondary)
        }
    }
    
    private var progressTracker: some View {
        VStack(alignment: .trailing, spacing: 4) {
            ProgressView(value: min(progress, 1.0)) // Protezione per non eccedere il 100% visivo
                .tint(.blue)
                .scaleEffect(x: 1, y: 1.2)
            
            Text("\(currentValue) / \(trophy.targetValue)")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.blue)
        }
        .padding(.top, 4)
    }
}
