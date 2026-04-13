import SwiftUI

struct TrophiesView: View {
    // Colleghiamo il ViewModel per leggere i progressi
    @EnvironmentObject var viewModel: CashFlowViewModel
    
    var body: some View {
        List {
            Section {
                // Iteriamo su tutti i trofei definiti in TrophyData
                ForEach(TrophyData.allTrophies) { trophy in
                    TrophyRow(
                        trophy: trophy,
                        currentValue: viewModel.currentProgressValue(for: trophy.id),
                        progress: viewModel.progressPercentage(for: trophy),
                        isUnlocked: viewModel.unlockedTrophyIDs.contains(trophy.id)
                    )
                }
            } header: {
                Text("Obiettivi e Missioni")
            } footer: {
                Text("Completa le missioni per sbloccare tutti i trofei!")
            }
        }
        .navigationTitle("Trofei")
        .listStyle(InsetGroupedListStyle())
    }
}
