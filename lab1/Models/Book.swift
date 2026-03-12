import Foundation

// MARK: - Book Subclass
class BookModel: LibraryItem {
    private var author: String
    private var genre: String
    private var pageCount: Int
    
    init(id: String, title: String, author: String, genre: String, pageCount: Int) {
        self.author = author
        self.genre = genre
        self.pageCount = pageCount
        super.init(id: id, title: title)
    }
    
    
    
    // Getters
    func getAuthor() -> String { return author }
    func getGenre() -> String { return genre }
    func getPageCount() -> Int { return pageCount }
    
    // Setters
    func setAuthor(_ author: String) { self.author = author }
    func setGenre(_ genre: String) { self.genre = genre }
    func setPageCount(_ count: Int) { self.pageCount = count }
    
    
    
    // Override method
    override func displayDetails() {
        print("📚 КІТАП: \(getTitle())")
        print("   ID: \(getId()) | Автор: \(author)")
        print("   Жанр: \(genre) | Беттер: \(pageCount)")
        print("   Статус: \(isItemBorrowed() ? "Алынған" : "Бос") | Сатып алыну саны: \(getBorrowCount())")
    }
}
