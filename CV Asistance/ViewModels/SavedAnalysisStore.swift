
import Foundation

struct SavedAnalysis: Identifiable, Codable {
    let id: UUID
    let cvName: String
    let analysisText: String
    let date: Date

    init(cvName: String, analysisText: String) {
        id = UUID()
        self.cvName = cvName
        self.analysisText = analysisText
        date = Date()
    }
}

class SavedAnalysisStore: ObservableObject {
    @Published var savedAnalyses: [SavedAnalysis] = []

    private let storageKey = "SavedAnalyses"

    init() {
        load()
    }

    func saveAnalysis(cvName: String, text: String) {
        var current = savedAnalyses
        let newItem = SavedAnalysis(cvName: cvName, analysisText: text)
        current.append(newItem)
        savedAnalyses = current
        persist()
    }

    func deleteAnalysis(at offsets: IndexSet) {
        savedAnalyses.remove(atOffsets: offsets)
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(savedAnalyses) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([SavedAnalysis].self, from: data)
        {
            savedAnalyses = decoded
        }
    }
}
