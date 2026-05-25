import Foundation

// MARK: - Stats Struct
struct LibraryStats: Codable {
    var totalItems: Int
    var borrowedItems: Int
    var availableItems: Int
    var mostBorrowedGenre: String
    var totalBorrowCount: Int

    private enum CodingKeys: String, CodingKey {
        case totalItems = "total_items"
        case borrowedItems = "borrowed_items"
        case availableItems = "available_items"
        case mostBorrowedGenre = "most_borrowed_genre"
        case totalBorrowCount = "total_borrow_count"
        case purchasedItems = "purchased_items"
        case mostPurchasedGenre = "most_purchased_genre"
        case totalPurchaseCount = "total_purchase_count"
    }

    init(totalItems: Int, borrowedItems: Int, availableItems: Int, mostBorrowedGenre: String, totalBorrowCount: Int) {
        self.totalItems = totalItems
        self.borrowedItems = borrowedItems
        self.availableItems = availableItems
        self.mostBorrowedGenre = mostBorrowedGenre
        self.totalBorrowCount = totalBorrowCount
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        totalItems = try container.decode(Int.self, forKey: .totalItems)
        availableItems = try container.decode(Int.self, forKey: .availableItems)
        borrowedItems = try container.decodeIfPresent(Int.self, forKey: .borrowedItems)
            ?? container.decodeIfPresent(Int.self, forKey: .purchasedItems)
            ?? 0
        mostBorrowedGenre = try container.decodeIfPresent(String.self, forKey: .mostBorrowedGenre)
            ?? container.decodeIfPresent(String.self, forKey: .mostPurchasedGenre)
            ?? "Жоқ"
        totalBorrowCount = try container.decodeIfPresent(Int.self, forKey: .totalBorrowCount)
            ?? container.decodeIfPresent(Int.self, forKey: .totalPurchaseCount)
            ?? 0
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(totalItems, forKey: .totalItems)
        try container.encode(borrowedItems, forKey: .borrowedItems)
        try container.encode(availableItems, forKey: .availableItems)
        try container.encode(mostBorrowedGenre, forKey: .mostBorrowedGenre)
        try container.encode(totalBorrowCount, forKey: .totalBorrowCount)
    }
}
