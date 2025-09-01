import Foundation
import SwiftUI

@MainActor
final class ResumeViewModel: ObservableObject {
    @Published var cvText: String = ""
    @Published var cvName: String = ""
    @Published var isAnalyzing: Bool = false
    @Published var analysisResult: String = ""

    @Published var score: Int? = nil

    @Published var showSnackbar: Bool = false
    @Published var snackbarMessage: String = ""

    private let agent = ResumeAgent()
    private var store: SavedAnalysisStore

    @Published var errorMessage: String? = nil {
        didSet {
            if let error = errorMessage, !error.isEmpty {
                snackbarMessage = error
                showSnackbar = true

                Task {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    withAnimation {
                        showSnackbar = false
                    }
                    errorMessage = nil
                }
            }
        }
    }

    init(store: SavedAnalysisStore) {
        self.store = store
    }

    func updateStore(_ newStore: SavedAnalysisStore) {
        self.store = newStore
    }

    @MainActor
    func analyzeCV() async {
        guard !cvText.isEmpty else {
            errorMessage = "Please enter your CV first."
            return
        }

        isAnalyzing = true
        defer { isAnalyzing = false }

        do {
            let result = try await agent.analyze(cvText: cvText)
            print(result)
            score = await agent.getScore(text: result)
            analysisResult = result
            print(score!)
        } catch {
            errorMessage = "Error: \(error.localizedDescription)"
            score = nil
        }
    }

    func saveAnalysis() {
        store.saveAnalysis(cvName: cvName, text: analysisResult)
        snackbarMessage = "Saved Successfully"
        showSnackbar = true

        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            showSnackbar = false
        }
    }
}
