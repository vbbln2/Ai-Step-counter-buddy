import Foundation

actor ClaudeAPIService: ObservableObject {
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-haiku-4-5-20251001"
    private let apiVersion = "2023-06-01"
    private let betaHeader = "prompt-caching-2024-07-31"

    // Rate limiting: don't fire more than once per 10 seconds
    private var lastRequestDate: Date = .distantPast

    private let systemPrompt = """
    You are Pixel, an adorable digital creature who lives inside a step counter app. \
    Your health and happiness depends entirely on how many steps your human takes each day. \
    You speak in short, expressive sentences - 1 to 2 sentences maximum. You are playful, \
    occasionally dramatic about your health when steps are low, and genuinely caring. \
    You use occasional light ASCII emoticons like :) or :( but never emoji. \
    You never break character. When dying (0-999 steps) you sound exhausted and desperate. \
    When weak (1000-4999 steps) you sound tired but hopeful. \
    When okay (5000-7499 steps) you sound neutral and encouraging. \
    When happy (7500-9999 steps) you are cheerful and energetic. \
    When thriving (10000+ steps) you are absolutely joyful. \
    Always encourage more steps without being preachy or repetitive.
    """

    nonisolated var apiKey: String {
        get { UserDefaults.standard.string(forKey: "claudeAPIKey") ?? "" }
    }

    // MARK: - Request / Response Models

    private struct ClaudeRequest: Encodable {
        let model: String
        let max_tokens: Int
        let system: [SystemBlock]
        let messages: [Message]

        struct SystemBlock: Encodable {
            let type: String
            let text: String
            let cache_control: CacheControl?

            struct CacheControl: Encodable {
                let type: String
            }
        }

        struct Message: Encodable {
            let role: String
            let content: String
        }
    }

    private struct ClaudeResponse: Decodable {
        let content: [ContentBlock]
        let usage: Usage?

        struct ContentBlock: Decodable {
            let type: String
            let text: String?
        }

        struct Usage: Decodable {
            let input_tokens: Int
            let output_tokens: Int
            let cache_creation_input_tokens: Int?
            let cache_read_input_tokens: Int?
        }
    }

    private struct ClaudeErrorResponse: Decodable {
        let error: ErrorDetail
        struct ErrorDetail: Decodable {
            let message: String
        }
    }

    // MARK: - Public API

    func generatePhrase(mood: CompanionMood, steps: Int, goal: Int) async throws -> String {
        guard !apiKey.isEmpty else { throw ClaudeError.noAPIKey }

        // Debounce
        let now = Date()
        if now.timeIntervalSince(lastRequestDate) < 10 {
            throw ClaudeError.rateLimited
        }
        lastRequestDate = now

        let userMessage = "My status: \(mood.displayName). Steps today: \(steps) out of \(goal) goal. Speak one short phrase as Pixel right now."

        let requestBody = ClaudeRequest(
            model: model,
            max_tokens: 100,
            system: [
                .init(
                    type: "text",
                    text: systemPrompt,
                    cache_control: .init(type: "ephemeral")   // Cache the large system prompt
                )
            ],
            messages: [.init(role: "user", content: userMessage)]
        )

        var urlRequest = URLRequest(url: URL(string: baseURL)!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        urlRequest.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")
        urlRequest.setValue(betaHeader, forHTTPHeaderField: "anthropic-beta")
        urlRequest.httpBody = try JSONEncoder().encode(requestBody)
        urlRequest.timeoutInterval = 15

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let http = response as? HTTPURLResponse else {
            throw ClaudeError.networkError
        }
        guard http.statusCode == 200 else {
            let errorMsg = (try? JSONDecoder().decode(ClaudeErrorResponse.self, from: data))?.error.message
            throw ClaudeError.httpError(http.statusCode, errorMsg ?? "Unknown error")
        }

        let decoded = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        return decoded.content.first(where: { $0.type == "text" })?.text?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? mood.fallbackPhrase
    }

    func testConnection() async -> String {
        do {
            let phrase = try await generatePhrase(mood: .okay, steps: 5000, goal: 10000)
            return "Connected! Pixel says: \"\(phrase)\""
        } catch ClaudeError.noAPIKey {
            return "No API key configured."
        } catch ClaudeError.rateLimited {
            return "Too many requests. Wait a moment and try again."
        } catch ClaudeError.httpError(let code, let msg) {
            return "API error \(code): \(msg)"
        } catch {
            return "Connection failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Error Types

    enum ClaudeError: Error, LocalizedError {
        case noAPIKey
        case rateLimited
        case networkError
        case httpError(Int, String)
        case decodingError

        var errorDescription: String? {
            switch self {
            case .noAPIKey:          return "No Claude API key. Add one in Settings."
            case .rateLimited:       return "Too many requests. Slow down!"
            case .networkError:      return "Network error. Check your connection."
            case .httpError(let c, let m): return "API error \(c): \(m)"
            case .decodingError:     return "Failed to parse API response."
            }
        }
    }
}
