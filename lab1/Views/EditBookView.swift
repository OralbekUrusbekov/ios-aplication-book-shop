import SwiftUI

struct EditBookView: View {
    let book: BookModel
    @ObservedObject var viewModel: LibraryViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title: String
    @State private var author: String
    @State private var genre: String
    @State private var pageCount: String
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    let genres = ["Роман", "Поэзия", "Драма", "Тарихи", "Фантастика", "Детектив", "Басқа"]
    
    init(book: BookModel, viewModel: LibraryViewModel) {
        self.book = book
        self.viewModel = viewModel
        _title = State(initialValue: book.getTitle())
        _author = State(initialValue: book.getAuthor())
        _genre = State(initialValue: book.getGenre())
        _pageCount = State(initialValue: String(book.getPageCount()))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Кітап ақпаратын өңдеу")) {
                    TextField("Атауы", text: $title)
                        .autocapitalization(.words)
                    
                    TextField("Авторы", text: $author)
                        .autocapitalization(.words)
                    
                    Picker("Жанр", selection: $genre) {
                        ForEach(genres, id: \.self) { genre in
                            Text(genre).tag(genre)
                        }
                    }
                    
                    TextField("Бет саны", text: $pageCount)
                        .keyboardType(.numberPad)
                }
                
                Section {
                    Button("Сақтау") {
                        saveChanges()
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Кітапты өңдеу")
            .navigationBarItems(trailing: Button("Болдырмау") {
                presentationMode.wrappedValue.dismiss()
            })
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("Қате"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
    
    private func saveChanges() {
        if title.isEmpty {
            alertMessage = "Атауы бос болмауы керек!"
            showingAlert = true
            return
        }
        
        let pages = Int(pageCount) ?? 0
        
        viewModel.updateBook(
            byId: book.getId(),
            title: title,
            author: author.isEmpty ? "Белгісіз" : author,
            genre: genre,
            pageCount: pages
        )
        
        presentationMode.wrappedValue.dismiss()
    }
}
