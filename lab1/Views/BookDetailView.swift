import SwiftUI

struct BookDetailView: View {
    let book: BookModel
    @ObservedObject var viewModel: LibraryViewModel
    @State private var showingEditSheet = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Image(systemName: "book.circle.fill")
                        .resizable()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading) {
                        Text(book.getTitle())
                            .font(.largeTitle)
                            .bold()
                        Text(book.getAuthor())
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                
                // Details
                Group {
                    DetailRow(icon: "number", title: "ID", value: book.getId())
                    DetailRow(icon: "tag", title: "Жанр", value: book.getGenre())
                    DetailRow(icon: "book.pages", title: "Беттер саны", value: "\(book.getPageCount())")
                    DetailRow(icon: "arrow.left.arrow.right", title: "Сатып алыну саны", value: "\(book.getBorrowCount())")
                }
                
                // Status
                HStack {
                    Image(systemName: book.isItemBorrowed() ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                        .foregroundColor(book.isItemBorrowed() ? .red : .green)
                    Text(book.isItemBorrowed() ? "Қазір сатып алынған" : "Қолжетімді")
                        .font(.headline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(book.isItemBorrowed() ? Color.red.opacity(0.1) : Color.green.opacity(0.1))
                .cornerRadius(10)
                
                // Action Buttons
                HStack(spacing: 20) {
                    Button(action: borrowBook) {
                        Label("Кітап алу", systemImage: "book")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(book.isItemBorrowed() ? Color.gray : Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .disabled(book.isItemBorrowed())
                    
                    Button(action: returnBook) {
                        Label("Қайтару", systemImage: "arrow.left")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(book.isItemBorrowed() ? Color.blue : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .disabled(!book.isItemBorrowed())
                }
                .padding(.horizontal)
                
                // Edit Button
                Button(action: { showingEditSheet = true }) {
                    Label("Кітапты өңдеу", systemImage: "pencil")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
            }
            .padding()
        }
        .navigationTitle("Кітап детальдары")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditSheet) {
            EditBookView(book: book, viewModel: viewModel)
        }
        .alert(isPresented: $showingAlert) {
            Alert(title: Text("Хабарлама"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    private func borrowBook() {
        viewModel.borrowBook(byId: book.getId())
        alertMessage = "✅ '\(book.getTitle())' сәтті алынды"
        showingAlert = true
    }
    
    private func returnBook() {
        viewModel.returnBook(byId: book.getId())
        alertMessage = "✅ '\(book.getTitle())' сәтті қайтарылды"
        showingAlert = true
    }
}
