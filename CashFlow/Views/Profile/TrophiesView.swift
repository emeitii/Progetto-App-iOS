import SwiftUI

struct TrophiesView: View {
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    var body: some View {
        List {
            
            
            trophyListSection
        }
        .navigationTitle("Trofei")
        .navigationBarTitleDisplayMode(.inline)
        .listStyle(InsetGroupedListStyle())
    }
    
    // MARK: - Sottoviste
    
    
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
