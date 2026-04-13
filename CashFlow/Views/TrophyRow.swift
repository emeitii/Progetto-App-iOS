import SwiftUI

struct TrophyRow: View {
    let trophy: Trophy
    let currentValue: Int
    let progress: Double
    let isUnlocked: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Icona con sfondo circolare
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color.yellow.opacity(0.15) : Color.secondary.opacity(0.1))
                    .frame(width: 56, height: 56)
                
                Image(systemName: trophy.icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(isUnlocked ? .yellow : .secondary)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(trophy.title)
                    .font(.headline)
                    .foregroundColor(isUnlocked ? .primary : .secondary)
                
                Text(trophy.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                // Barra di progresso dinamica
                if !isUnlocked {
                    VStack(alignment: .trailing, spacing: 4) {
                        ProgressView(value: progress)
                            .tint(.blue)
                            .scaleEffect(x: 1, y: 1.5, anchor: .center)
                        
                        Text("\(currentValue) / \(trophy.targetValue)")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.blue)
                    }
                    .padding(.top, 4)
                }
            }
            
            Spacer()
            
            if isUnlocked {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
        }
        .padding(.vertical, 10)
    }
}
