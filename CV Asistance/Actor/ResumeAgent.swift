import Foundation

actor ResumeAgent {
    private let aiService = AIService()

    func analyze(cvText: String) async throws -> String {
        guard !cvText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ResumeAgentError.emptyCV
        }
        print(cvText)
        let result = try await aiService.analyzeCv(cvText)
        return result
    }

    func getScore(text: String) -> Int {
        return aiService.extractScore(from: text) ?? 0
    }

    enum ResumeAgentError: Error, LocalizedError {
        case emptyCV

        var errorDescription: String? {
            switch self {
            case .emptyCV:
                return "CV metni boş olamaz."
            }
        }
    }
}
