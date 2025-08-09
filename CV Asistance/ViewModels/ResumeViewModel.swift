import Foundation
import SwiftUI

@MainActor
final class ResumeViewModel: ObservableObject {
    @Published var cvText: String = ""
    @Published var isAnalyzing: Bool = false
    @Published var analysisResult: String = ""
    @Published var errorMessage: String?
    @Published var score: Int? = nil

    private let agent = ResumeAgent()
    
    @MainActor
    func analyzeCV() async {
        guard !cvText.isEmpty else {
            errorMessage = "Lütfen önce CV metni girin."
            return
        }

        isAnalyzing = true
        defer { isAnalyzing = false }

        do { 
            let result = try await agent.analyze(cvText: cvText)
            print(result)
            self.score = await agent.getScore(text: result)
            analysisResult = result
            print(self.score!)
        } catch {
            errorMessage = "Bir hata oluştu: \(error.localizedDescription)"
            self.score = nil
        }
    }
}
