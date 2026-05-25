import Foundation

enum APIError: LocalizedError {
    case unauthorized
    case invalidResponse
    case serverError(Int)

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Session expired. Please log in again."
        case .invalidResponse:
            return "Invalid server response."
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        }
    }
}

class APIService {
    static let shared = APIService()
    private let baseURL = "http://127.0.0.1:8000"
    
    private var token: String? {
        return AuthManager.shared.token
    }
    
    private func getHeaders() -> [String: String] {
        var headers = ["Content-Type": "application/json"]
        if let token = token {
            headers["Authorization"] = "Bearer \(token)"
        }
        return headers
    }

    private func appendUTF8(_ text: String, to data: inout Data) throws {
        guard let chunk = text.data(using: .utf8) else {
            throw URLError(.cannotDecodeContentData)
        }
        data.append(chunk)
    }

    private func data(for request: URLRequest, allowedStatusCodes: Range<Int> = 200..<300) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        if httpResponse.statusCode == 401 {
            throw APIError.unauthorized
        }
        guard allowedStatusCodes.contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        return data
    }
    
    func fetchBooks() async throws -> [APIBook] {
        guard let url = URL(string: "\(baseURL)/books/") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = getHeaders()
        
        let data = try await data(for: request)
        return try JSONDecoder().decode([APIBook].self, from: data)
    }
    
    func fetchStats() async throws -> LibraryStats {
        guard let url = URL(string: "\(baseURL)/stats/") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = getHeaders()
        
        let data = try await data(for: request)
        return try JSONDecoder().decode(LibraryStats.self, from: data)
    }

    func fetchOpenLibraryBooks(query: String = "swift programming") async throws -> [OpenLibraryBook] {
        var components = URLComponents(string: "https://openlibrary.org/search.json")
        components?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: "10")
        ]
        guard let url = components?.url else { throw URLError(.badURL) }

        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(OpenLibraryResponse.self, from: data).docs
    }
    
    func addBook(id: String, titles: [String: String], authors: [String: String], genre: String, pageCount: Int, imageURL: String? = nil) async throws {
        guard let url = URL(string: "\(baseURL)/books/") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = getHeaders()
        
        var body: [String: Any] = [
            "id": id,
            "title_kk": titles["kk"] ?? "", "title_ru": titles["ru"] ?? "", "title_en": titles["en"] ?? "",
            "author_kk": authors["kk"] ?? "", "author_ru": authors["ru"] ?? "", "author_en": authors["en"] ?? "",
            "genre": genre,
            "page_count": pageCount
        ]
        if let imageURL, !imageURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            body["image_url"] = imageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        _ = try await data(for: request)
    }
    
    func updateBook(id: String, titles: [String: String], authors: [String: String], genre: String, pageCount: Int, imageURL: String? = nil, isBorrowed: Bool? = nil) async throws {
        guard let url = URL(string: "\(baseURL)/books/\(id)") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.allHTTPHeaderFields = getHeaders()
        
        var body: [String: Any] = [
            "title_kk": titles["kk"] ?? "", "title_ru": titles["ru"] ?? "", "title_en": titles["en"] ?? "",
            "author_kk": authors["kk"] ?? "", "author_ru": authors["ru"] ?? "", "author_en": authors["en"] ?? "",
            "genre": genre,
            "page_count": pageCount
        ]
        if let isBorrowed = isBorrowed {
            body["is_borrowed"] = isBorrowed
        }
        if let imageURL {
            body["image_url"] = imageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        _ = try await data(for: request)
    }
    
    func deleteBook(id: String) async throws {
        guard let url = URL(string: "\(baseURL)/books/\(id)") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.allHTTPHeaderFields = getHeaders()
        _ = try await data(for: request)
    }
    
    func borrowReturnBook(id: String, isBorrowed: Bool) async throws {
        guard let url = URL(string: "\(baseURL)/books/\(id)") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.allHTTPHeaderFields = getHeaders()
        
        let body = ["is_borrowed": isBorrowed]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        _ = try await data(for: request)
    }
    
    func addReview(bookId: String, rating: Int, comment: String) async throws -> Review {
        guard let url = URL(string: "\(baseURL)/books/\(bookId)/reviews/") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = getHeaders()
        
        let body = ["rating": rating, "comment": comment] as [String : Any]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let data = try await data(for: request)
        return try JSONDecoder().decode(Review.self, from: data)
    }
    
    func uploadImage(bookId: String, imageData: Data) async throws -> String {
        guard let url = URL(string: "\(baseURL)/books/\(bookId)/upload-image/") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        var headers = getHeaders()
        headers["Content-Type"] = "multipart/form-data; boundary=\(boundary)"
        request.allHTTPHeaderFields = headers
        
        var body = Data()
        try appendUTF8("--\(boundary)\r\n", to: &body)
        try appendUTF8("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n", to: &body)
        try appendUTF8("Content-Type: image/jpeg\r\n\r\n", to: &body)
        body.append(imageData)
        try appendUTF8("\r\n--\(boundary)--\r\n", to: &body)
        
        request.httpBody = body
        
        let data = try await data(for: request)
        let response = try JSONDecoder().decode([String: String].self, from: data)
        return response["image_url"] ?? ""
    }
    
    func getFullURL(for path: String?) -> URL? {
        guard let path = path else { return nil }
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            return URL(string: path)
        }
        return URL(string: "\(baseURL)\(path)")
    }
}
