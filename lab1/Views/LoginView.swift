import SwiftUI

struct LoginView: View {
    @State private var username = ""
    @State private var password = ""
    @State private var isRegistering = false
    @State private var fullName = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    
    var body: some View {
        VStack(spacing: 25) {
            Image(systemName: "book.circle.fill")
                .resizable()
                .frame(width: 100, height: 100)
                .foregroundColor(AppTheme.primary)
                .padding(.top, 50)
            
            Text(isRegistering ? "Тіркелу" : "Кіру")
                .font(.largeTitle)
                .bold()
            
            VStack(spacing: 15) {
                if isRegistering {
                    TextField("Толық аты-жөніңіз", text: $fullName)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(10)
                }
                
                TextField("Пайдаланушы аты", text: $username)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                    .autocapitalization(.none)
                
                SecureField("Құпия сөз", text: $password)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: handleAuth) {
                if isLoading {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(isRegistering ? "Тіркелу" : "Кіру")
                        .bold()
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppTheme.primary)
            .foregroundColor(.white)
            .cornerRadius(10)
            .padding(.horizontal)
            
            Button(action: { isRegistering.toggle() }) {
                Text(isRegistering ? "Аккаунтыңыз бар ма? Кіру" : "Аккаунтыңыз жоқ па? Тіркелу")
                    .foregroundColor(AppTheme.primary)
            }
            
            Spacer()
        }
    }
    
    func handleAuth() {
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                if isRegistering {
                    let user = try await register()
                    // After register, auto login
                    let tokenRes = try await login()
                    AuthManager.shared.saveSession(token: tokenRes.access_token, user: user)
                } else {
                    let tokenRes = try await login()
                    let user = try await fetchMe(token: tokenRes.access_token)
                    AuthManager.shared.saveSession(token: tokenRes.access_token, user: user)
                }
            } catch {
                errorMessage = "Қате: \(error.localizedDescription)"
            }
            isLoading = false
        }
    }
    
    func login() async throws -> TokenResponse {
        guard let url = URL(string: "http://127.0.0.1:8000/token") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let body = "username=\(username)&password=\(password)"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(TokenResponse.self, from: data)
    }
    
    func register() async throws -> User {
        guard let url = URL(string: "http://127.0.0.1:8000/register") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = ["username": username, "password": password, "full_name": fullName]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(User.self, from: data)
    }
    
    func fetchMe(token: String) async throws -> User {
        guard let url = URL(string: "http://127.0.0.1:8000/users/me") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(User.self, from: data)
    }
}
