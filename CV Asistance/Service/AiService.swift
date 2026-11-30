import Foundation

struct OpenRouterRequest: Encodable {
    let model: String
    let messages: [[String: String]]
}

struct OpenRouterResponse: Decodable {
    struct Choice: Decodable {
        let message: Message
    }

    struct Message: Decodable {
        let content: String
    }

    let choices: [Choice]
}

struct OpenRouterErrorResponse: Decodable {
    struct APIError: Decodable {
        let message: String?
        let code: Int?
    }

    let error: APIError?
    let user_id: String?
}

final class AIService {
    private let modelID = "google/gemma-4-31b-it:free"
    private let baseURL = URL(string: "https://openrouter.ai/api/v1/chat/completions")!

    func extractScore(from text: String) -> Int? {
        let pattern = #"\*{0,2}Final Score:\*{0,2}\s*(\d{1,3})%"#
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
           let range = Range(match.range(at: 1), in: text) {
            return Int(text[range])
        }
        return nil
    }

    func analyzeCv(_ text: String) async throws -> String {
        let messages = [
            [
                "role": "system",
                "content": """
                You are a professional CV reviewer.
                Respond in clear, actionable bullet points.
                At the end, give an overall score between 0 and 100 that represents the CV's quality.
                The score must be clearly labeled as 'Final Score: X%'.
                """
            ],
            [
                "role": "user",
                "content": "Please review and analyze this CV:\n\(text)"
            ]
        ]
        return try await sendChatRequest(messages: messages)
    }

    func simplePrompt(_ prompt: String) async throws -> String {
        let messages = [
            ["role": "system", "content": "You are a helpful assistant."],
            ["role": "user", "content": prompt]
        ]
        return try await sendChatRequest(messages: messages)
    }

    private func sendChatRequest(messages: [[String: String]]) async throws -> String {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.setValue(getAPIKey(), forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        // Optional OpenRouter headers
        request.setValue("CV Analyzer iOS", forHTTPHeaderField: "X-Title")
        request.setValue("https://example.com", forHTTPHeaderField: "HTTP-Referer")

        let body = OpenRouterRequest(model: modelID, messages: messages)
        request.httpBody = try JSONEncoder().encode(body)

        print("Using model:", modelID)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard httpResponse.statusCode == 200 else {
            let apiError = try? JSONDecoder().decode(OpenRouterErrorResponse.self, from: data)
            let message = apiError?.error?.message
                ?? String(data: data, encoding: .utf8)
                ?? "Unknown error"

            throw NSError(
                domain: "OpenRouterAPI",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "API error (\(httpResponse.statusCode)): \(message)"]
            )
        }

        let decoded = try JSONDecoder().decode(OpenRouterResponse.self, from: data)
        return decoded.choices.first?.message.content ?? ""
    }

    private func getAPIKey() -> String {
        guard
            let path = Bundle.main.path(forResource: "Environment", ofType: "plist"),
            let dict = NSDictionary(contentsOfFile: path),
            let key = dict["OPENROUTER_API_KEY"] as? String
        else {
            fatalError("OPENROUTER_API_KEY not found in Environment.plist")
        }

        return "Bearer \(key)"
    }
}
