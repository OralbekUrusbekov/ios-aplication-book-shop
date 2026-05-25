import Foundation

struct BookCategory: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    
    enum CodingKeys: String, CodingKey {
        case name
    }
}
