import Foundation

actor ResumeAgent {
    private let aiService = AIService()

    func analyze(cvText: String) async throws -> String {
        guard !cvText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ResumeAgentError.emptyCV
        }

        // Gerekirse burada preprocessing yapılabilir (örneğin CV metni kırpılabilir vs.)
        let result = try await aiService.analyzeCV(cvText)
        return result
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
