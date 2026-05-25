import Foundation

// Бекендтен келетін кітап моделі
struct APIBook: Codable, Identifiable {
    let id: String
    let title_kk: String
    let title_ru: String
    let title_en: String
    let author_kk: String
    let author_ru: String
    let author_en: String
    let genre: String
    let page_count: Int
    let is_borrowed: Bool
    let borrow_count: Int
    let image_url: String?
    let file_url: String?
    let owner_id: Int?
    let reviews: [Review]?
    
    func getTitle(lang: String) -> String {
        if lang == "kk" { return title_kk }
        if lang == "ru" { return title_ru }
        return title_en
    }
    
    func getAuthor(lang: String) -> String {
        if lang == "kk" { return author_kk }
        if lang == "ru" { return author_ru }
        return author_en
    }
}

// Бекендтен келетін пікір моделі
struct Review: Codable, Identifiable {
    let id: Int
    let book_id: String
    let rating: Int
    let comment: String
    let created_at: String
}

struct OpenLibraryResponse: Codable {
    let docs: [OpenLibraryBook]
}

struct OpenLibraryBook: Codable, Identifiable {
    let key: String
    let title: String
    let author_name: [String]?
    let first_publish_year: Int?

    var id: String { key }
    var authorText: String { author_name?.first ?? "Unknown author" }
    var yearText: String { first_publish_year.map(String.init) ?? "N/A" }
}
