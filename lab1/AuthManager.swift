import Foundation
import Combine

class AuthManager: ObservableObject {
    static let shared = AuthManager()
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var token: String?
    
    private let tokenKey = "auth_token"
    private let userKey = "current_user"
    
    init() {
        loadSession()
    }
    
    func saveSession(token: String, user: User) {
        self.token = token
        self.currentUser = user
        self.isAuthenticated = true
        
        UserDefaults.standard.set(token, forKey: tokenKey)
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
        }
    }
    
    func logout() {
        self.token = nil
        self.currentUser = nil
        self.isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)
    }
    
    private func loadSession() {
        if let savedToken = UserDefaults.standard.string(forKey: tokenKey),
           let savedUserData = UserDefaults.standard.data(forKey: userKey),
           let savedUser = try? JSONDecoder().decode(User.self, from: savedUserData) {
            self.token = savedToken
            self.currentUser = savedUser
            self.isAuthenticated = true
        }
    }
}
