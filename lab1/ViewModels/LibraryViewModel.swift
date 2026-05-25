import Foundation
import SwiftUI
import Combine

class LibraryViewModel: ObservableObject {
    @Published var books: [APIBook] = []
    @Published var publicBooks: [OpenLibraryBook] = []
    @Published var stats: LibraryStats?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedLanguage = "kk" // "kk", "ru", "en"
    
    // --- Localization Helper ---
    func localizedString(_ key: String) -> String {
        let translations: [String: [String: String]] = [
            "app_title": ["kk": "📚 BookShop", "ru": "📚 Книжный Магазин", "en": "📚 BookShop"],
            "books_tab": ["kk": "Кітаптар", "ru": "Книги", "en": "Books"],
            "stats_tab": ["kk": "Статистика", "ru": "Статистика", "en": "Stats"],
            "profile_tab": ["kk": "Профиль", "ru": "Профиль", "en": "Profile"],
            "add_book": ["kk": "Жаңа кітап", "ru": "Новая книга", "en": "New Book"],
            "edit_book": ["kk": "Өңдеу", "ru": "Изменить", "en": "Edit"],
            "save": ["kk": "Сақтау", "ru": "Сохранить", "en": "Save"],
            "cancel": ["kk": "Болдырмау", "ru": "Отмена", "en": "Cancel"],
            "delete": ["kk": "Өшіру", "ru": "Удалить", "en": "Delete"],
            "borrow": ["kk": "Сатып алу", "ru": "Купить", "en": "Buy"],
            "return": ["kk": "Қайтару", "ru": "Вернуть", "en": "Return"],
            "search_placeholder": ["kk": "Іздеу...", "ru": "Поиск...", "en": "Search..."],
            "reviews": ["kk": "Пікірлер", "ru": "Отзывы", "en": "Reviews"],
            "leave_review": ["kk": "Пікір қалдыру", "ru": "Оставить отзыв", "en": "Leave a review"],
            "no_books": ["kk": "Кітаптар табылмады", "ru": "Книги не найдены", "en": "No books found"],
            "total_items": ["kk": "Барлығы", "ru": "Всего", "en": "Total"],
            "available": ["kk": "Бос", "ru": "Свободно", "en": "Available"],
            "borrowed": ["kk": "Сатып алынған", "ru": "Куплено", "en": "Purchased"],
            "language": ["kk": "Тіл", "ru": "Язык", "en": "Language"]
            ,
            "subtitle": ["kk": "Кітап сатып алу, сақтау және басқару", "ru": "Покупайте, сохраняйте и управляйте книгами", "en": "Buy, save, and manage books"],
            "loading_books": ["kk": "Кітаптар жүктелуде", "ru": "Книги загружаются", "en": "Loading books"],
            "continue_reading": ["kk": "Оқуды жалғастыру", "ru": "Продолжить чтение", "en": "Continue reading"],
            "today_pick": ["kk": "Бүгінгі ұсыныс", "ru": "Рекомендация дня", "en": "Today’s pick"],
            "featured_books": ["kk": "Танымал кітаптар", "ru": "Популярные книги", "en": "Popular books"],
            "catalog": ["kk": "Каталог", "ru": "Каталог", "en": "Catalog"],
            "all_genres": ["kk": "Барлығы", "ru": "Все", "en": "All"],
            "empty_hint": ["kk": "Іздеу немесе фильтрді өзгертіп көріңіз", "ru": "Попробуйте изменить поиск или фильтр", "en": "Try changing search or filter"],
            "book_about": ["kk": "Кітап туралы", "ru": "О книге", "en": "About the book"],
            "pages": ["kk": "Беттер", "ru": "Страницы", "en": "Pages"],
            "sales": ["kk": "Сатылым", "ru": "Продажи", "en": "Sales"],
            "review_count": ["kk": "Пікір", "ru": "Отзывы", "en": "Reviews"],
            "your_book": ["kk": "Сіздің кітабыңыз", "ru": "Ваша книга", "en": "Your book"],
            "genre": ["kk": "Жанр", "ru": "Жанр", "en": "Genre"],
            "author": ["kk": "Автор", "ru": "Автор", "en": "Author"],
            "status": ["kk": "Статус", "ru": "Статус", "en": "Status"],
            "on_sale": ["kk": "Сатылымда", "ru": "В продаже", "en": "On sale"],
            "no_reviews": ["kk": "Әзірге пікір жоқ", "ru": "Пока нет отзывов", "en": "No reviews yet"],
            "write_short_review": ["kk": "Қысқа пікір жазыңыз", "ru": "Напишите короткий отзыв", "en": "Write a short review"],
            "stats_title": ["kk": "Статистика", "ru": "Статистика", "en": "Statistics"],
            "stats_subtitle": ["kk": "Сатылым, каталог және жанрлар бойынша қысқа аналитика", "ru": "Короткая аналитика по продажам, каталогу и жанрам", "en": "A quick view of sales, catalog, and genres"],
            "summary": ["kk": "Қорытынды", "ru": "Итоги", "en": "Summary"],
            "conversion": ["kk": "Конверсия", "ru": "Конверсия", "en": "Conversion"],
            "top_genre": ["kk": "Ең танымал жанр", "ru": "Самый популярный жанр", "en": "Top genre"],
            "total_sales": ["kk": "Жалпы сатып алу саны", "ru": "Всего покупок", "en": "Total purchases"],
            "genres": ["kk": "Жанрлар", "ru": "Жанры", "en": "Genres"],
            "profile": ["kk": "Профиль", "ru": "Профиль", "en": "Profile"],
            "account": ["kk": "Жеке кабинет", "ru": "Личный кабинет", "en": "Account"],
            "my_books": ["kk": "Менің кітаптарым", "ru": "Мои книги", "en": "My books"],
            "i_bought": ["kk": "Сатып алдым", "ru": "Куплено", "en": "Bought"],
            "technical_demo": ["kk": "Техникалық демо", "ru": "Техническое демо", "en": "Technical demo"],
            "logout": ["kk": "Шығу", "ru": "Выйти", "en": "Log out"],
            "cover": ["kk": "Кітап мұқабасы", "ru": "Обложка книги", "en": "Book cover"],
            "cover_upload": ["kk": "Файл жүктеу", "ru": "Загрузить файл", "en": "Upload file"],
            "cover_link": ["kk": "Сілтеме", "ru": "Ссылка", "en": "Link"],
            "cover_url": ["kk": "Сурет URL", "ru": "URL изображения", "en": "Image URL"],
            "choose_photo": ["kk": "Сурет таңдау", "ru": "Выбрать фото", "en": "Choose photo"],
            "photo_selected": ["kk": "Сурет таңдалды", "ru": "Фото выбрано", "en": "Photo selected"],
            "take_photo": ["kk": "Камерамен түсіру", "ru": "Снять камерой", "en": "Take photo"],
            "camera_unavailable": ["kk": "Бұл құрылғыда камера қолжетімді емес.", "ru": "Камера недоступна на этом устройстве.", "en": "Camera is not available on this device."],
            "message": ["kk": "Хабарлама", "ru": "Сообщение", "en": "Message"],
            "ok": ["kk": "OK", "ru": "OK", "en": "OK"],
            "required_error": ["kk": "Барлық тілдегі атаулар мен ID міндетті!", "ru": "ID и названия на всех языках обязательны!", "en": "ID and titles in all languages are required!"],
            "ai_chat_tab": ["kk": "AI Чат", "ru": "AI Чат", "en": "AI Chat"],
            "ai_chat_title": ["kk": "AI Көмекші", "ru": "AI Ассистент", "en": "AI Assistant"],
            "ai_chat_placeholder": ["kk": "Сұрағыңызды жазыңыз...", "ru": "Введите ваш вопрос...", "en": "Type your question..."],
            "ai_chat_enter_api_key": ["kk": "OpenRouter API кілтін енгізіңіз", "ru": "Введите OpenRouter API ключ", "en": "Enter OpenRouter API Key"],
            "api_key": ["kk": "API Кілт", "ru": "API Ключ", "en": "API Key"],
            "save_key": ["kk": "Сақтау", "ru": "Сохранить", "en": "Save"],
            "ai_chat_suggestion_1": ["kk": "Кітапханам туралы айтып берші", "ru": "Расскажи о моей библиотеке", "en": "Tell me about my library"],
            "ai_chat_suggestion_2": ["kk": "Кітап тауып берші", "ru": "Порекомендуй книгу", "en": "Recommend a book"],
            "ai_chat_suggestion_3": ["kk": "Кітап оқудың пайдасы", "ru": "Польза чтения книг", "en": "Benefits of reading books"],
            "ai_chat_model": ["kk": "AI Үлгісі", "ru": "Модель AI", "en": "AI Model"],
            "thinking_process": ["kk": "Ойлану барысы...", "ru": "Процесс мышления...", "en": "Thinking process..."],
            "key_saved": ["kk": "Кілт сақталды", "ru": "Ключ сохранен", "en": "Key saved"],
            "no_key_warning": ["kk": "Чатты бастау үшін алдымен OpenRouter API кілтін енгізіңіз. Оны openrouter.ai сайтынан алуға болады.", "ru": "Для начала чата введите OpenRouter API ключ. Вы можете получить его на сайте openrouter.ai.", "en": "To start chat, please enter your OpenRouter API Key. You can get it on openrouter.ai."],
            "clear_chat_title": ["kk": "Чатты тазалау", "ru": "Очистить чат", "en": "Clear Chat"],
            "clear_chat_confirm": ["kk": "Тазалау", "ru": "Очистить", "en": "Clear"],
            "clear_chat_message": ["kk": "Барлық хабарламалар тарихы өшіріледі. Бұл әрекетті болдырмау мүмкін емес.", "ru": "Вся история сообщений будет удалена. Это действие нельзя отменить.", "en": "All message history will be deleted. This action cannot be undone."]
        ]
        return translations[key]?[selectedLanguage] ?? key
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupAuthSubscription()
    }
    
    private func setupAuthSubscription() {
        AuthManager.shared.$isAuthenticated
            .receive(on: RunLoop.main)
            .sink { [weak self] isAuthenticated in
                guard let self = self else { return }
                if isAuthenticated {
                    Task {
                        await self.refreshData()
                    }
                } else {
                    self.books = []
                    self.stats = nil
                }
            }
            .store(in: &cancellables)
    }
    
    @MainActor
    func refreshData() async {
        guard AuthManager.shared.isAuthenticated else { 
            print("DEBUG: User not authenticated")
            return 
        }
        isLoading = books.isEmpty
        errorMessage = nil
        do {
            let fetchedBooks = try await APIService.shared.fetchBooks()
            print("DEBUG: Fetched \(fetchedBooks.count) books from server")
            self.books = fetchedBooks
            do {
                self.stats = try await APIService.shared.fetchStats()
            } catch {
                print("DEBUG: Stats fetch failed, using local stats: \(error)")
                self.stats = makeStats(from: fetchedBooks)
            }
            CoreDataStack.shared.saveSnapshot(books: fetchedBooks, user: AuthManager.shared.currentUser)
            isLoading = false
            loadPublicBooksIfNeeded()
        } catch {
            print("DEBUG: Error fetching data: \(error)")
            
            // Ignore task cancellation errors
            if error is CancellationError || (error as? URLError)?.code == .cancelled {
                isLoading = false
                return
            }
            
            if handleUnauthorized(error) {
                isLoading = false
                return
            }
            errorMessage = "Серверден оқу қатесі. Соңғы сақталған деректер көрсетіледі."
            let currentUserId = Int64(AuthManager.shared.currentUser?.id ?? 0)
            let cachedBooks = CoreDataStack.shared.fetchCachedBooks(for: currentUserId)
            if !cachedBooks.isEmpty {
                self.books = cachedBooks
                self.stats = makeStats(from: cachedBooks)
            }

            isLoading = false
            loadPublicBooksIfNeeded()
        }
    }
    
    @MainActor
    func addReview(bookId: String, rating: Int, comment: String) async {
        do {
            _ = try await APIService.shared.addReview(bookId: bookId, rating: rating, comment: comment)
            await refreshData()
        } catch {
            _ = handleUnauthorized(error)
            print("Error adding review: \(error)")
        }
    }
    
    @MainActor
    func addBook(id: String, titles: [String: String], authors: [String: String], genre: String, pageCount: Int, imageURL: String? = nil) async {
        isLoading = true
        do {
            try await APIService.shared.addBook(id: id, titles: titles, authors: authors, genre: genre, pageCount: pageCount, imageURL: imageURL)
            await refreshData()
        } catch {
            _ = handleUnauthorized(error)
            print("Error adding book: \(error)")
        }
        isLoading = false
    }
    
    @MainActor
    func updateBook(id: String, titles: [String: String], authors: [String: String], genre: String, pageCount: Int, imageURL: String? = nil) async {
        isLoading = true
        do {
            try await APIService.shared.updateBook(id: id, titles: titles, authors: authors, genre: genre, pageCount: pageCount, imageURL: imageURL)
            await refreshData()
        } catch {
            _ = handleUnauthorized(error)
            print("Error updating book: \(error)")
        }
        isLoading = false
    }
    
    @MainActor
    func deleteBook(byId id: String) async {
        do {
            try await APIService.shared.deleteBook(id: id)
            await refreshData()
        } catch {
            _ = handleUnauthorized(error)
            print("Error deleting book: \(error)")
        }
    }
    
    @MainActor
    func borrowBook(byId id: String) async {
        do {
            try await APIService.shared.borrowReturnBook(id: id, isBorrowed: true)
            await refreshData()
        } catch {
            _ = handleUnauthorized(error)
            print("Error borrowing book: \(error)")
        }
    }
    
    @MainActor
    func returnBook(byId id: String) async {
        do {
            try await APIService.shared.borrowReturnBook(id: id, isBorrowed: false)
            await refreshData()
        } catch {
            _ = handleUnauthorized(error)
            print("Error returning book: \(error)")
        }
    }
    
    func filterBooks(status: String, searchText: String) -> [APIBook] {
        var filtered = books
        
        // Статус бойынша сүзгілеу
        if status == "Бос" || status == "Свободно" || status == "Available" {
            filtered = filtered.filter { !$0.is_borrowed }
        } else if status == "Алынған" || status == "Взято" || status == "Borrowed" ||
                    status == "Сатып алынған" || status == "Куплено" || status == "Purchased" {
            filtered = filtered.filter { $0.is_borrowed }
        }
        
        // Мәтін бойынша іздеу
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.getTitle(lang: selectedLanguage).localizedCaseInsensitiveContains(searchText) ||
                $0.getAuthor(lang: selectedLanguage).localizedCaseInsensitiveContains(searchText)
            }
        }
        return filtered
    }

    private func mostCommonGenre(in books: [APIBook]) -> String {
        let grouped = Dictionary(grouping: books, by: \.genre)
        return grouped.max { $0.value.count < $1.value.count }?.key ?? "Жоқ"
    }

    private func makeStats(from books: [APIBook]) -> LibraryStats {
        LibraryStats(
            totalItems: books.count,
            borrowedItems: books.filter { $0.is_borrowed }.count,
            availableItems: books.filter { !$0.is_borrowed }.count,
            mostBorrowedGenre: mostCommonGenre(in: books),
            totalBorrowCount: books.reduce(0) { $0 + $1.borrow_count }
        )
    }

    @MainActor
    func handleUnauthorized(_ error: Error) -> Bool {
        guard case APIError.unauthorized = error else {
            return false
        }
        errorMessage = "Сессия аяқталды. Қайта кіріңіз."
        books = []
        stats = nil
        AuthManager.shared.logout()
        return true
    }

    private func loadPublicBooksIfNeeded() {
        guard publicBooks.isEmpty else { return }
        Task {
            let fetchedPublicBooks = (try? await APIService.shared.fetchOpenLibraryBooks(query: "book design")) ?? []
            await MainActor.run {
                self.publicBooks = fetchedPublicBooks
            }
        }
    }
}
