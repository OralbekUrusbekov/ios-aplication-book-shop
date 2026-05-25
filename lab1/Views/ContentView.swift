import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @State private var showingAddBook = false
    @State private var searchText = ""
    @State private var selectedFilter = ""
    @State private var selectedGenre = "Барлығы"

    private var filterOptions: [String] {
        [
            viewModel.localizedString("total_items"),
            viewModel.localizedString("available"),
            viewModel.localizedString("borrowed")
        ]
    }

    private var genres: [String] {
        [viewModel.localizedString("all_genres")] + Array(Set(viewModel.books.map(\.genre))).sorted()
    }

    private var filteredBooks: [APIBook] {
        let filtered = viewModel.filterBooks(status: selectedFilter, searchText: searchText)
        guard selectedGenre != viewModel.localizedString("all_genres") else { return filtered }
        return filtered.filter { $0.genre == selectedGenre }
    }

    private var availableCount: Int {
        viewModel.books.filter { !$0.is_borrowed }.count
    }

    private var purchasedCount: Int {
        viewModel.books.filter { $0.is_borrowed }.count
    }

    private var featuredBooks: [APIBook] {
        Array(viewModel.books.sorted { $0.borrow_count > $1.borrow_count }.prefix(8))
    }

    private var continueBook: APIBook? {
        viewModel.books.first { $0.is_borrowed } ?? featuredBooks.first
    }

    init(viewModel: LibraryViewModel) {
        self.viewModel = viewModel
        _selectedFilter = State(initialValue: viewModel.localizedString("total_items"))
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    if let errorMessage = viewModel.errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(AppTheme.warning)
                            .padding(.horizontal)
                    }

                    if viewModel.isLoading && viewModel.books.isEmpty {
                        loadingState
                    } else {
                        if let continueBook {
                            ContinueReadingCard(book: continueBook, lang: viewModel.selectedLanguage, viewModel: viewModel)
                                .padding(.horizontal)
                        }

                        if !featuredBooks.isEmpty {
                            featuredShelf
                        }

                        catalogSection
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Color(.systemBackground))
            .navigationTitle("")
            .navigationBarHidden(true)
            .refreshable {
                await viewModel.refreshData()
            }
            .searchable(text: $searchText, prompt: viewModel.localizedString("search_placeholder"))
            .onChange(of: viewModel.selectedLanguage) { _, _ in
                selectedFilter = viewModel.localizedString("total_items")
                selectedGenre = viewModel.localizedString("all_genres")
            }
            .onChange(of: viewModel.books.map(\.genre)) { _, _ in
                if !genres.contains(selectedGenre) {
                    selectedGenre = viewModel.localizedString("all_genres")
                }
            }
            .sheet(isPresented: $showingAddBook) {
                AddBookView(viewModel: viewModel)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("BookShop")
                        .font(.system(size: 36, weight: .black))
                    Text(viewModel.localizedString("subtitle"))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button(action: { showingAddBook = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(AppTheme.primary, in: Circle())
                        .shadow(color: AppTheme.primary.opacity(0.28), radius: 12, x: 0, y: 8)
                }
                .accessibilityLabel(viewModel.localizedString("add_book"))
            }

            HStack(spacing: 10) {
                HomeMetric(title: viewModel.localizedString("total_items"), value: viewModel.books.count, icon: "books.vertical.fill", color: AppTheme.primary)
                HomeMetric(title: viewModel.localizedString("available"), value: availableCount, icon: "checkmark.circle.fill", color: AppTheme.success)
                HomeMetric(title: viewModel.localizedString("borrowed"), value: purchasedCount, icon: "bag.fill", color: AppTheme.warning)
            }
        }
        .padding(.horizontal)
    }

    private var loadingState: some View {
        VStack(spacing: 14) {
            ProgressView()
                .scaleEffect(1.15)
            Text(viewModel.localizedString("loading_books"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }

    private var featuredShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(viewModel.localizedString("featured_books"))
                    .font(.title2.weight(.black))
                Spacer()
                Text("\(featuredBooks.count)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(AppTheme.softSurface, in: Capsule())
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(featuredBooks) { book in
                        NavigationLink(destination: BookDetailView(book: book, viewModel: viewModel)) {
                            FeaturedBookCard(book: book, lang: viewModel.selectedLanguage)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var catalogSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(viewModel.localizedString("catalog"))
                    .font(.title2.weight(.black))
                Spacer()
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(0.75)
                }
            }
            .padding(.horizontal)

            Picker("Фильтр", selection: $selectedFilter) {
                ForEach(filterOptions, id: \.self) { option in
                    Text(option)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(genres, id: \.self) { genre in
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedGenre = genre
                            }
                        } label: {
                            Text(genre)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(selectedGenre == genre ? .white : .primary)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 9)
                                .background(selectedGenre == genre ? AppTheme.primary : AppTheme.softSurface, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }

            if filteredBooks.isEmpty {
                emptyState
                    .padding(.horizontal)
            } else {
                VStack(spacing: 0) {
                    ForEach(filteredBooks) { book in
                        NavigationLink(destination: BookDetailView(book: book, viewModel: viewModel)) {
                            BookRow(book: book, lang: viewModel.selectedLanguage)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 2)
                        }
                        .buttonStyle(.plain)

                        if book.id != filteredBooks.last?.id {
                            Divider()
                                .padding(.leading, 84)
                        }
                    }
                }
                .padding(.vertical, 6)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.horizontal)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(viewModel.localizedString("no_books"))
                .font(.headline)
            Text(viewModel.localizedString("empty_hint"))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct HomeMetric: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(color)
                Spacer()
            }

            Text("\(value)")
                .font(.system(size: 24, weight: .black))

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct ContinueReadingCard: View {
    let book: APIBook
    let lang: String
    @ObservedObject var viewModel: LibraryViewModel

    var body: some View {
        NavigationLink(destination: BookDetailView(book: book, viewModel: viewModel)) {
            HStack(spacing: 16) {
                BookCoverView(book: book, width: 64, height: 94)

                VStack(alignment: .leading, spacing: 8) {
                    Text(book.is_borrowed ? viewModel.localizedString("continue_reading") : viewModel.localizedString("today_pick"))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.primary)
                    Text(book.getTitle(lang: lang))
                        .font(.title3.weight(.black))
                        .lineLimit(2)
                    Text(book.getAuthor(lang: lang))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    ProgressView(value: min(Double(book.borrow_count + 1) / 20.0, 1.0))
                        .tint(AppTheme.primary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [AppTheme.primary.opacity(0.13), AppTheme.success.opacity(0.08), AppTheme.softSurface],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct FeaturedBookCard: View {
    let book: APIBook
    let lang: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            BookCoverView(book: book, width: 112, height: 156)

            Text(book.getTitle(lang: lang))
                .font(.system(size: 15, weight: .bold))
                .lineLimit(2)
                .frame(width: 112, alignment: .leading)

            Text(book.genre)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(width: 112, alignment: .leading)
        }
    }
}
