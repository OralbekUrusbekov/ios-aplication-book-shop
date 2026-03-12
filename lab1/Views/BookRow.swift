import SwiftUI

struct BookRow: View {
    let book: BookModel
    
    var body: some View {
        HStack {
            // Book icon with color based on genre
            Image(systemName: "book.closed.fill")
                .foregroundColor(book.isItemBorrowed() ? .red : .green)
                .font(.title2)
            
            VStack(alignment: .leading) {
                Text(book.getTitle())
                    .font(.headline)
                Text(book.getAuthor())
                    .font(.subheadline)
                    .foregroundColor(.gray)
                HStack {
                    Text(book.getGenre())
                        .font(.caption)
                        .padding(4)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                    
                    if book.getPageCount() > 0 {
                        Text("\(book.getPageCount()) бет")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            
            Spacer()
            
            // Status indicator
            VStack(alignment: .trailing) {
                Text(book.isItemBorrowed() ? "📕 Алынған" : "📗 Бос")
                    .font(.caption)
                    .foregroundColor(book.isItemBorrowed() ? .red : .green)
                
                Text("Сатып алу: \(book.getBorrowCount())")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
}
