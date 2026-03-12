import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = LibraryViewModel()
    @State private var showingAddBook = false
    @State private var searchText = ""
    @State private var selectedFilter = "Барлығы"
    @State private var showingStats = false
    
    let filterOptions = ["Барлығы", "Қолжетімді", "Алынған"]
    
    var filteredBooks: [BookModel] {
        viewModel.filterBooks(by: selectedFilter, searchText: searchText)
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Filter Picker
                Picker("Фильтр", selection: $selectedFilter) {
                    ForEach(filterOptions, id: \.self) { option in
                        Text(option)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Book List
                List {
                    ForEach(filteredBooks, id: \.itemId) { book in
                        NavigationLink(destination: BookDetailView(book: book, viewModel: viewModel)) {
                            BookRow(book: book)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let book = filteredBooks[index]
                            viewModel.deleteBook(byId: book.getId())
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Кітап немесе автор іздеу")
                
                if filteredBooks.isEmpty {
                    VStack {
                        Image(systemName: "book.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("Кітаптар табылмады")
                            .foregroundColor(.gray)
                    }
                    .padding()
                }
            }
            .navigationTitle("📚 Кітапханам")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingStats = true }) {
                        Image(systemName: "chart.bar")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddBook = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddBook) {
                AddBookView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingStats) {
                StatisticsView(viewModel: viewModel)
            }
        }
    }
}
