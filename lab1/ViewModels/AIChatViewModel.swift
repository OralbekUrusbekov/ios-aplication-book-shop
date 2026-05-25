import Foundation
import SwiftUI
import Combine

class AIChatViewModel: ObservableObject {
    @Published var messages: [AIChatMessage] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var apiKey: String = ""
    @Published var selectedModel: String = "deepseek/deepseek-chat" // "deepseek/deepseek-chat" or "deepseek/deepseek-r1"
    
    private let apiKeyKey = "openrouter_api_key"
    private var chatHistoryKey: String {
        let username = AuthManager.shared.currentUser?.username ?? "guest"
        return "ai_chat_history_\(username)"
    }
    private let selectedModelKey = "ai_chat_selected_model"
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadApiKey()
        loadSelectedModel()
        setupAuthSubscription()
    }
    
    private func setupAuthSubscription() {
        AuthManager.shared.$currentUser
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.loadChatHistory()
            }
            .store(in: &cancellables)
    }
    
    func saveApiKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(trimmed, forKey: apiKeyKey)
        self.apiKey = trimmed
    }
    
    func loadApiKey() {
        self.apiKey = UserDefaults.standard.string(forKey: apiKeyKey) ?? ""
    }
    
    func saveSelectedModel(_ model: String) {
        UserDefaults.standard.set(model, forKey: selectedModelKey)
        self.selectedModel = model
    }
    
    private func loadSelectedModel() {
        self.selectedModel = UserDefaults.standard.string(forKey: selectedModelKey) ?? "deepseek/deepseek-chat"
    }
    
    func clearChat() {
        self.messages = []
        UserDefaults.standard.removeObject(forKey: chatHistoryKey)
    }
    
    private func saveChatHistory() {
        if let encoded = try? JSONEncoder().encode(messages) {
            UserDefaults.standard.set(encoded, forKey: chatHistoryKey)
        }
    }
    
    func loadChatHistory() {
        if let data = UserDefaults.standard.data(forKey: chatHistoryKey),
           let decoded = try? JSONDecoder().decode([AIChatMessage].self, from: data) {
            self.messages = decoded
        } else {
            self.messages = []
        }
    }
    
    @MainActor
    func sendMessage(_ content: String, libraryBooks: [APIBook], language: String) async {
        let userTrimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !userTrimmed.isEmpty else { return }
        
        // Add User message
        let userMessage = AIChatMessage(id: UUID(), role: "user", content: userTrimmed, timestamp: Date())
        messages.append(userMessage)
        saveChatHistory()
        
        isLoading = true
        errorMessage = nil
        
        do {
            let useDirectOpenRouter = !apiKey.isEmpty
            
            let url: URL
            var headers: [String: String] = [:]
            
            if useDirectOpenRouter {
                guard let directUrl = URL(string: "https://openrouter.ai/api/v1/chat/completions") else {
                    throw URLError(.badURL)
                }
                url = directUrl
                headers = [
                    "Authorization": "Bearer \(apiKey)",
                    "Content-Type": "application/json",
                    "HTTP-Referer": "https://github.com/OralbekUrusbekov/ios-aplication-book-shop",
                    "X-Title": "BookShop iOS App"
                ]
            } else {
                // Call local backend proxy
                guard let backendUrl = URL(string: "http://127.0.0.1:8000/ai/chat") else {
                    throw URLError(.badURL)
                }
                url = backendUrl
                headers = [
                    "Content-Type": "application/json"
                ]
                // Add JWT token from AuthManager if authenticated
                if let token = AuthManager.shared.token {
                    headers["Authorization"] = "Bearer \(token)"
                }
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            for (key, val) in headers {
                request.setValue(val, forHTTPHeaderField: key)
            }
            
            // Build system prompt with library context
            let booksContext = libraryBooks.isEmpty ? "No books in the library yet." : libraryBooks.map { book in
                "- [\(book.id)] Title: \"\(book.getTitle(lang: language))\", Author: \"\(book.getAuthor(lang: language))\", Genre: \"\(book.genre)\", Pages: \(book.page_count), Status: \(book.is_borrowed ? "Purchased" : "Available")"
            }.joined(separator: "\n")
            
            let systemPrompt = """
You are an intelligent AI Assistant for a personal library iOS app called BookShop.
The user's current selected language is \(language) (kk = Kazakh, ru = Russian, en = English). You MUST respond in this language (\(language)).
Here is the real-time list of books in the user's library:
\(booksContext)

Answer questions about these books (e.g. list books, count them, suggest what to read next, calculate reading stats based on pages, etc.) or give general book recommendation and reading advice. Keep responses friendly, structured, and helpful. Use markdown list formats if appropriate.
"""
            
            // Convert history to OpenRouter format
            var openRouterMessages: [[String: String]] = []
            openRouterMessages.append(["role": "system", "content": systemPrompt])
            
            // Limit history to last 10 messages to save context/tokens
            let historyLimit = 10
            let recentMessages = messages.suffix(historyLimit)
            for msg in recentMessages {
                // If reasoning is present, we reconstitute the thinking block so the assistant has its context
                var contentText = msg.content
                if let reasoning = msg.reasoning {
                    contentText = "<think>\n\(reasoning)\n</think>\n\(contentText)"
                }
                openRouterMessages.append(["role": msg.role, "content": contentText])
            }
            
            let requestBody: [String: Any] = [
                "model": selectedModel,
                "messages": openRouterMessages,
                "temperature": 0.7,
                "max_tokens": 500
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            if httpResponse.statusCode == 401 {
                if !useDirectOpenRouter {
                    await MainActor.run {
                        AuthManager.shared.logout()
                    }
                    throw APIError.unauthorized
                } else {
                    throw NSError(domain: "OpenRouter", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid API Key. Please check your OpenRouter key."])
                }
            } else if httpResponse.statusCode != 200 {
                // Try parsing details from backend or OpenRouter
                if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let detail = errorJson["detail"] as? String {
                        throw NSError(domain: "Server", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: detail])
                    } else if let errorDict = errorJson["error"] as? [String: Any],
                              let errorMsg = errorDict["message"] as? String {
                        throw NSError(domain: "OpenRouter", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorMsg])
                    }
                }
                throw APIError.serverError(httpResponse.statusCode)
            }
            
            // Parse response
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let choices = json["choices"] as? [[String: Any]],
               let firstChoice = choices.first,
               let message = firstChoice["message"] as? [String: Any],
               let assistantContent = message["content"] as? String {
                
                // Parse think tags
                let parsed = parseThinking(from: assistantContent)
                
                let assistantMsg = AIChatMessage(
                    id: UUID(),
                    role: "assistant",
                    content: parsed.content,
                    reasoning: parsed.reasoning,
                    timestamp: Date()
                )
                
                messages.append(assistantMsg)
                saveChatHistory()
            } else {
                throw APIError.invalidResponse
            }
            
        } catch {
            print("AI Chat Error: \(error)")
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    private func parseThinking(from text: String) -> (reasoning: String?, content: String) {
        let thinkStart = "<think>"
        let thinkEnd = "</think>"
        
        guard let startRange = text.range(of: thinkStart) else {
            return (nil, text)
        }
        
        if let endRange = text.range(of: thinkEnd) {
            let reasoning = String(text[startRange.upperBound..<endRange.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
            var content = String(text[..<startRange.lowerBound]) + String(text[endRange.upperBound...])
            content = content.trimmingCharacters(in: .whitespacesAndNewlines)
            return (reasoning.isEmpty ? nil : reasoning, content)
        } else {
            // Unclosed think tag
            let reasoning = String(text[startRange.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
            let content = String(text[..<startRange.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
            return (reasoning.isEmpty ? nil : reasoning, content)
        }
    }
}

struct AIChatMessage: Identifiable, Codable, Equatable {
    let id: UUID
    let role: String // "user" or "assistant"
    var content: String
    var reasoning: String?
    let timestamp: Date
}
