import Foundation

// MARK: - Stats Struct
struct LibraryStats {
    var totalItems: Int
    var borrowedItems: Int
    var availableItems: Int
    var mostBorrowedGenre: String
    var totalBorrowCount: Int
    
    func displayStats() {
        print("\n========== КІТАПХАНА СТАТИСТИКАСЫ ==========")
        print("Барлық элементтер: \(totalItems)")
        print("Сатып алынғандар: \(borrowedItems)")
        print("Қолжетімділер: \(availableItems)")
        print("Ең көп сатып алынған жанр: \(mostBorrowedGenre)")
        print("Жалпы сатып алыну саны: \(totalBorrowCount)")
        print("===========================================\n")
    }
}
