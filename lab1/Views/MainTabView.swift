import SwiftUI

struct MainTabView: View {
    @StateObject private var viewModel = LibraryViewModel()
    @StateObject private var authManager = AuthManager.shared
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                TabView {
                    ContentView(viewModel: viewModel)
                        .tabItem {
                            Label(viewModel.localizedString("books_tab"), systemImage: "books.vertical.fill")
                        }

                    StatisticsView(viewModel: viewModel)
                        .tabItem {
                            Label(viewModel.localizedString("stats_tab"), systemImage: "chart.bar.fill")
                        }
                    
                    AIChatView(libraryViewModel: viewModel)
                        .tabItem {
                            Label(viewModel.localizedString("ai_chat_tab"), systemImage: "bubble.left.and.bubble.right.fill")
                        }
                    
                    ProfileView(viewModel: viewModel)
                        .tabItem {
                            Label(viewModel.localizedString("profile_tab"), systemImage: "person.fill")
                        }
                }
                .accentColor(AppTheme.primary)
            } else {
                LoginView()
            }
        }
    }
}
