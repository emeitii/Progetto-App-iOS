import SwiftUI

struct TrophiesView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    var body: some View {
        List {
            statsSummarySection
            
            trophyListSection
        }
        .navigationTitle("Trofei")
        .listStyle(InsetGroupedListStyle())
    }
    
    // MARK: - Sottoviste
    
    private var statsSummarySection: some View {
        Section {
            HStack {
                Spacer()
                VStack(spacing: 8) {
                    Text("\(viewModel.unlockedTrophyIDs.count) / \(TrophyData.allTrophies.count)")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow)
                    
                    Text("Trofei Sbloccati")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.vertical)
        }
    }
    
    private var trophyListSection: some View {
        Section {
            ForEach(TrophyData.allTrophies) { trophy in
                TrophyRow(
                    trophy: trophy,
                    currentValue: viewModel.currentProgressValue(for: trophy.id),
                    progress: viewModel.progressPercentage(for: trophy),
                    isUnlocked: viewModel.unlockedTrophyIDs.contains(trophy.id)
                )
                .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
            }
        } header: {
            Text("Obiettivi e Missioni")
        } footer: {
            Text("Completa le missioni per sbloccare tutti i trofei!")
        }
    }
}
