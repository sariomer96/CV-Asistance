import Foundation

 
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

class AIService {
    
    func extractScore(from text: String) -> Int? {
        let pattern = #"\*{0,2}Final Score:\*{0,2}\s*(\d{1,3})%"#


        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
           let range = Range(match.range(at: 1), in: text) {
            return Int(text[range])
        }
        return nil
    }

    func getAPIKey() -> String {
         
        guard
            let path = Bundle.main.path(forResource: "Environment", ofType: "plist"),
            let dict = NSDictionary(contentsOfFile: path),
            let key = dict["OPENROUTER_API_KEY"] as? String
        else {
            fatalError("❌ OPENROUTER_API_KEY not found in Environment.plist")
        }
        return "Bearer \(key)" // ✅ Burada Bearer ekleniyor
    }

  
    private let modelID = "mistralai/mistral-7b-instruct" // ✅ Geçerli ve ücretsiz model

    func analyzeCV(_ text: String) async throws -> String {
        
         
        guard let url = URL(string: "https://openrouter.ai/api/v1/chat/completions") else {
            throw URLError(.badURL)
        }
         let apiKey = getAPIKey()
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = OpenRouterRequest(
            model: modelID,
            messages: [
                [
                      "role": "system",
                      "content": """
                      You are a professional CV reviewer.
                      Respond in clear, actionable bullet points.
                      At the end, give an overall score between 0 and 100 that represents the CV's quality.
                      The score must be clearly labeled as 'Final Score: X%'.
                      """
                  ],
                ["role": "user", "content": "Please review and analyze this CV:\n\(text)"]
            ]
        )

        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        if httpResponse.statusCode != 200 {
            let bodyText = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw NSError(domain: "OpenRouterAPI", code: httpResponse.statusCode, userInfo: [
                NSLocalizedDescriptionKey: "API error (\(httpResponse.statusCode)): \(bodyText)"
            ])
        }

        let decoded = try JSONDecoder().decode(OpenRouterResponse.self, from: data)
        return decoded.choices.first?.message.content ?? "No analysis result found."
    }
}
