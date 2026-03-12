import Foundation
import Combine

// MARK: - Base Class
class LibraryItem: ObservableObject {
    // Encapsulation: private properties
    private var id: String
    private var title: String
    @Published private var isBorrowed: Bool
    private var borrowCount: Int
    
    // Computed property
    var itemInfo: String {
        return "\(title) - \(isBorrowed ? "Алынған" : "Қолжетімді")"
    }
    
    // Initializer
    init(id: String, title: String) {
        self.id = id
        self.title = title
        self.isBorrowed = false
        self.borrowCount = 0
    }
    
    func setBorrowCount(_ count: Int) {
        self.borrowCount = count
    }
    func setBorrowed(_ value: Bool) {
        self.isBorrowed = value
    }
   
    
    // Getters and Setters
    func getId() -> String { return id }
    func getTitle() -> String { return title }
    func getBorrowCount() -> Int { return borrowCount }
    func isItemBorrowed() -> Bool { return isBorrowed }
    
    func setTitle(_ newTitle: String) {
        self.title = newTitle
    }
    var itemId: String {
        return id
    }
    
    // Methods
    func borrowItem() {
        if !isBorrowed {
            isBorrowed = true
            borrowCount += 1
        }
    }
    
    func returnItem() {
        if isBorrowed {
            isBorrowed = false
        }
    }
    
    // Method to be overridden
    func displayDetails() {
        print("ID: \(id) | Атауы: \(title) | Статус: \(isBorrowed ? "Алынған" : "Бос") | Сатып алыну саны: \(borrowCount)")
    }
}
