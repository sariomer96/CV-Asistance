

import SwiftUI

struct SavedAnalysesView: View {
    @EnvironmentObject var store: SavedAnalysisStore

    var body: some View {
        VStack {
            List {
                ForEach(store.savedAnalyses) { analysis in
                    NavigationLink(destination: AnalysisDetailView(analysis: analysis)) {
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "doc.text")
                                    .font(.title2)
                                    .foregroundColor(.blue)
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
            .navigationTitle("Saved")
        }
    }
}

#Preview {
    SavedAnalysesView()
}
