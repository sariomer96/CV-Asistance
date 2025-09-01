

import SwiftUI

struct SavedAnalysesView: View {
    @EnvironmentObject var store: SavedAnalysisStore
    
    // MARK: - Text Constants
    private let analysisSavedText = "analysis saved"
    private let savedTitle = "Saved"

    var body: some View {
        VStack {
            Text("\(store.savedAnalyses.count) \(analysisSavedText)")
                .font(.system(
                    size: 16
                ))
                .foregroundColor(.secondary)
                .padding()
            List {
                ForEach(store.savedAnalyses) { analysis in
                    NavigationLink(destination: AnalysisDetailView(analysis: analysis)) {
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "doc.text")
                                    .font(.title2)
                                    .foregroundColor(Color.primaryBlue)
                                Text(analysis.cvName)
                                    .font(.headline)
                            }
                            Text(analysis.date, style: .date)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete(perform: store.deleteAnalysis)
            }
            .navigationTitle(savedTitle)
        }
    }
}

#Preview {
    SavedAnalysesView()
}
