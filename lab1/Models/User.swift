import Foundation

struct User: Codable {
    let id: Int
    let username: String
    let full_name: String?
}

struct TokenResponse: Codable {
    let access_token: String
    let token_type: String
}
