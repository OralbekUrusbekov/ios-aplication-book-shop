import SwiftUI

struct AddBookView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var id = ""
    @State private var title = ""
    @State private var author = ""
    @State private var genre = "Роман"
    @State private var pageCount = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    let genres = ["Роман", "Поэзия", "Драма", "Тарихи", "Фантастика", "Детектив", "Басқа"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Кітап ақпараты")) {
                    TextField("ID *", text: $id)
                        .autocapitalization(.allCharacters)
                    
                    TextField("Атауы *", text: $title)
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
                    Button("Кітап қосу") {
                        addBook()
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Жаңа кітап")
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
    
    private func addBook() {
        // Input validation
        if id.isEmpty {
            alertMessage = "ID міндетті!"
            showingAlert = true
            return
        }
        
        if title.isEmpty {
            alertMessage = "Атауы міндетті!"
            showingAlert = true
            return
        }
        
        let pages = Int(pageCount) ?? 0
        
        let newBook = BookModel(
            id: id.uppercased(),
            title: title,
            author: author.isEmpty ? "Белгісіз" : author,
            genre: genre,
            pageCount: pages
        )
        
        viewModel.addBook(newBook)
        presentationMode.wrappedValue.dismiss()
    }
}
