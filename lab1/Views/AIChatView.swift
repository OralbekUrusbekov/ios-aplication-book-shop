import SwiftUI

struct AIChatView: View {
    @ObservedObject var libraryViewModel: LibraryViewModel
    @StateObject private var chatViewModel = AIChatViewModel()
    @State private var inputText = ""
    @State private var showingClearConfirmation = false
    @State private var animateDots = false
    
    private let models = [
        ("deepseek/deepseek-chat", "DeepSeek Chat"),
        ("deepseek/deepseek-r1", "DeepSeek R1")
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                chatInterfaceView
            }
            .background(Color(.systemBackground))
            .navigationTitle(libraryViewModel.localizedString("ai_chat_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingClearConfirmation = true
                    }) {
                        Image(systemName: "trash")
                            .foregroundStyle(AppTheme.primary)
                    }
                    .disabled(chatViewModel.messages.isEmpty)
                }
            }
            .alert(libraryViewModel.localizedString("clear_chat_title"), isPresented: $showingClearConfirmation) {
                Button(libraryViewModel.localizedString("clear_chat_confirm"), role: .destructive) {
                    chatViewModel.clearChat()
                }
                Button(libraryViewModel.localizedString("cancel"), role: .cancel) {}
            } message: {
                Text(libraryViewModel.localizedString("clear_chat_message"))
            }
        }
    }
    

    
    // MARK: - Chat Interface View
    private var chatInterfaceView: some View {
        VStack(spacing: 0) {
            // Model Selector
            Picker(libraryViewModel.localizedString("ai_chat_model"), selection: $chatViewModel.selectedModel) {
                ForEach(models, id: \.0) { model in
                    Text(model.1).tag(model.0)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            .onChange(of: chatViewModel.selectedModel) { _, newValue in
                chatViewModel.saveSelectedModel(newValue)
            }
            
            Divider()
            
            if chatViewModel.messages.isEmpty {
                welcomeView
            } else {
                messageListView
            }
            
            Divider()
            
            // Input bar
            inputBarView
        }
    }
    
    // MARK: - Welcome / Suggestion View
    private var welcomeView: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer().frame(height: 30)
                
                ZStack {
                    Circle()
                        .fill(AppTheme.primary.opacity(0.12))
                        .frame(width: 80, height: 80)
                    Image(systemName: "sparkles")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppTheme.primary)
                }
                
                VStack(spacing: 8) {
                    Text(libraryViewModel.localizedString("ai_chat_title"))
                        .font(.title2.weight(.black))
                    Text(chatViewModel.selectedModel == "deepseek/deepseek-r1" ? "Powered by DeepSeek-R1 (Reasoning)" : "Powered by DeepSeek-V3")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }
                
                VStack(spacing: 12) {
                    suggestionButton(libraryViewModel.localizedString("ai_chat_suggestion_1"))
                    suggestionButton(libraryViewModel.localizedString("ai_chat_suggestion_2"))
                    suggestionButton(libraryViewModel.localizedString("ai_chat_suggestion_3"))
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
    
    private func suggestionButton(_ title: String) -> some View {
        Button(action: {
            inputText = title
            sendMessage()
        }) {
            HStack {
                Image(systemName: "bubble.left.and.bubble.right")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.primary)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundStyle(AppTheme.primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppTheme.primary.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Message List View
    private var messageListView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(chatViewModel.messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                    
                    if chatViewModel.isLoading {
                        loadingIndicator
                            .id("loading")
                    }
                    
                    if let error = chatViewModel.errorMessage {
                        errorCard(error)
                    }
                }
                .padding()
            }
            .onChange(of: chatViewModel.messages.count) { _, _ in
                scrollToBottom(proxy: proxy)
            }
            .onChange(of: chatViewModel.isLoading) { _, newValue in
                if newValue {
                    scrollToBottom(proxy: proxy)
                }
            }
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation {
            if chatViewModel.isLoading {
                proxy.scrollTo("loading", anchor: .bottom)
            } else if let lastMessage = chatViewModel.messages.last {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
    
    private var loadingIndicator: some View {
        HStack {
            HStack(spacing: 4) {
                Circle().fill(AppTheme.primary)
                    .frame(width: 6, height: 6)
                    .scaleEffect(animateDots ? 0.4 : 1.2)
                Circle().fill(AppTheme.primary)
                    .frame(width: 6, height: 6)
                    .scaleEffect(animateDots ? 1.2 : 0.4)
                Circle().fill(AppTheme.primary)
                    .frame(width: 6, height: 6)
                    .scaleEffect(animateDots ? 0.4 : 1.2)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .onAppear {
                withAnimation(Animation.easeInOut(duration: 0.6).repeatForever()) {
                    animateDots.toggle()
                }
            }
            Spacer()
        }
    }
    
    private func errorCard(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.octagon.fill")
                .foregroundStyle(AppTheme.danger)
            Text(message)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .background(AppTheme.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    
    // MARK: - Input Bar View
    private var inputBarView: some View {
        HStack(spacing: 12) {
            TextField(libraryViewModel.localizedString("ai_chat_placeholder"), text: $inputText)
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .font(.subheadline)
            
            Button(action: sendMessage) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : AppTheme.primary)
            }
            .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || chatViewModel.isLoading)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
    }
    
    private func sendMessage() {
        let textToSend = inputText
        inputText = ""
        Task {
            await chatViewModel.sendMessage(
                textToSend,
                libraryBooks: libraryViewModel.books,
                language: libraryViewModel.selectedLanguage
            )
        }
    }
    

}

// MARK: - Message Bubble Component
struct MessageBubble: View {
    let message: AIChatMessage
    @State private var isThinkingExpanded = true
    
    var body: some View {
        HStack {
            if message.role == "user" {
                Spacer()
                Text(message.content)
                    .font(.body)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .foregroundStyle(.white)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    // Display thinking process if present
                    if let reasoning = message.reasoning {
                        VStack(alignment: .leading, spacing: 6) {
                            Button(action: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                                    isThinkingExpanded.toggle()
                                }
                            }) {
                                HStack {
                                    Image(systemName: "brain.head.profile")
                                        .font(.caption.weight(.bold))
                                    Text("Ойлану барысы...") // Localization handled simple
                                        .font(.caption.weight(.bold))
                                    Spacer()
                                    Image(systemName: isThinkingExpanded ? "chevron.up" : "chevron.down")
                                        .font(.caption.weight(.bold))
                                }
                                .foregroundStyle(AppTheme.primary.opacity(0.85))
                            }
                            
                            if isThinkingExpanded {
                                Text(reasoning)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                    .padding(10)
                                    .background(Color.black.opacity(0.03), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(AppTheme.primary.opacity(0.12), lineWidth: 1)
                                    )
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                        }
                        .padding(.bottom, 4)
                        .frame(maxWidth: 300, alignment: .leading)
                    }
                    
                    Text(message.content)
                        .font(.body)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .foregroundStyle(.primary)
                }
                Spacer()
            }
        }
    }
}
