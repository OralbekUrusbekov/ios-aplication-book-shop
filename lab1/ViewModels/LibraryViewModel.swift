import Foundation
import SwiftUI
import Combine

class LibraryViewModel: ObservableObject {
    @Published private var items: [LibraryItem] = []
    private let userDefaultsKey = "savedBooks"
    
    init() {
        loadFromUserDefaults()
    }
    
    // MARK: - UserDefaults Persistence
    private func saveToUserDefaults() {
        var booksData: [[String: Any]] = []
        
        for item in items {
            if let book = item as? BookModel {
                let bookDict: [String: Any] = [
                    "id": book.getId(),
                    "title": book.getTitle(),
                    "author": book.getAuthor(),
                    "genre": book.getGenre(),
                    "pageCount": book.getPageCount(),
                    "isBorrowed": book.isItemBorrowed(),
                    "borrowCount": book.getBorrowCount()
                ]
                booksData.append(bookDict)
            }
        }
        
        UserDefaults.standard.set(booksData, forKey: userDefaultsKey)
    }
    
    private func loadFromUserDefaults() {
        guard let booksData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [[String: Any]] else {
            addSampleData()
            return
        }
        
        items.removeAll()
        
        for bookDict in booksData {
            if let id = bookDict["id"] as? String,
               let title = bookDict["title"] as? String,
               let author = bookDict["author"] as? String,
               let genre = bookDict["genre"] as? String,
               let pageCount = bookDict["pageCount"] as? Int,
               let isBorrowed = bookDict["isBorrowed"] as? Bool,
               let borrowCount = bookDict["borrowCount"] as? Int {
                
                let book = BookModel(id: id, title: title, author: author, genre: genre, pageCount: pageCount)
                
                // Restore state using reflection
                let mirror = Mirror(reflecting: book)
                for child in mirror.children {
                    if child.label == "isBorrowed" {
                        if let isBorrowedValue = child.value as? Bool {
                            if isBorrowedValue != isBorrowed {
                                if isBorrowed {
                                    book.borrowItem()
                                }
                            }
                        }
                    }
                }
                
                // Set borrowCount using setValue forKey
                book.setBorrowCount(borrowCount)
                
                items.append(book)
            }
        }
    }
    
    private func addSampleData() {
        items.append(BookModel(id: "B001", title: "Абай жолы", author: "Мұхтар Әуезов", genre: "Роман", pageCount: 1500))
        items.append(BookModel(id: "B002", title: "Көшпенділер", author: "Ілияс Есенберлин", genre: "Тарихи роман", pageCount: 800))
        items.append(BookModel(id: "B003", title: "Қан мен тер", author: "Әбдіжәміл Нұрпейісов", genre: "Роман", pageCount: 600))
        saveToUserDefaults()
    }
    
    // MARK: - Public Methods
    func getAllBooks() -> [BookModel] {
        return items.compactMap { $0 as? BookModel }
    }
    
    func addBook(_ book: BookModel) {
        items.append(book)
        saveToUserDefaults()
        objectWillChange.send()
    }
    
    func deleteBook(byId id: String) {
        items.removeAll { $0.getId() == id }
        saveToUserDefaults()
        objectWillChange.send()
    }
    
    func borrowBook(byId id: String) {
        if let item = items.first(where: { $0.getId() == id }) {
            item.borrowItem()
            saveToUserDefaults()
            objectWillChange.send()
        }
    }
    
    func returnBook(byId id: String) {
        if let item = items.first(where: { $0.getId() == id }) {
            item.returnItem()
            saveToUserDefaults()
            objectWillChange.send()
        }
    }
    
    func updateBook(byId id: String, title: String, author: String, genre: String, pageCount: Int) {
        if let book = items.first(where: { $0.getId() == id }) as? BookModel {
            book.setTitle(title)
            book.setAuthor(author)
            book.setGenre(genre)
            book.setPageCount(pageCount)
            saveToUserDefaults()
            objectWillChange.send()
        }
    }
    
    func searchBooks(by keyword: String) -> [BookModel] {
        let books = getAllBooks()
        if keyword.isEmpty {
            return books
        }
        return books.filter {
            $0.getTitle().localizedCaseInsensitiveContains(keyword) ||
            $0.getAuthor().localizedCaseInsensitiveContains(keyword)
        }
    }
    
    func calculateStatistics() -> LibraryStats {
        var totalBorrowCount = 0
        var borrowedCount = 0
        var genreCount: [String: Int] = [:]
        
        for item in items {
            if item.isItemBorrowed() {
                borrowedCount += 1
            }
            
            totalBorrowCount += item.getBorrowCount()
            
            if let book = item as? BookModel {
                genreCount[book.getGenre(), default: 0] += 1
            }
        }
        
        let mostBorrowedGenre = genreCount.max { $0.value < $1.value }?.key ?? "Жоқ"
        
        return LibraryStats(
            totalItems: items.count,
            borrowedItems: borrowedCount,
            availableItems: items.count - borrowedCount,
            mostBorrowedGenre: mostBorrowedGenre,
            totalBorrowCount: totalBorrowCount
        )
    }
    
    func filterBooks(by status: String, searchText: String) -> [BookModel] {
        var books = getAllBooks()
        
        switch status {
        case "Қолжетімді":
            books = books.filter { !$0.isItemBorrowed() }
        case "Алынған":
            books = books.filter { $0.isItemBorrowed() }
        default:
            break
        }
        
        if !searchText.isEmpty {
            books = books.filter {
                $0.getTitle().localizedCaseInsensitiveContains(searchText) ||
                $0.getAuthor().localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return books
    }
}

