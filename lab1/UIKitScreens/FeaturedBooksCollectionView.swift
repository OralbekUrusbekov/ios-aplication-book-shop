import SwiftUI
import UIKit

final class BookCoverCollectionCell: UICollectionViewCell {
    static let reuseIdentifier = "BookCoverCollectionCell"

    private let coverView = UIImageView()
    private let titleLabel = UILabel()
    private let genreLabel = UILabel()
    private let badgeLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureLayout()
    }

    func configure(with book: APIBook, language: String) {
        titleLabel.text = book.getTitle(lang: language)
        genreLabel.text = "\(book.genre) · \(book.borrow_count)"
        badgeLabel.text = book.is_borrowed ? "Сатып алынған" : "Сатылымда"
        badgeLabel.textColor = book.is_borrowed ? .systemGreen : .systemBlue
        coverView.tintColor = book.is_borrowed ? .systemGreen : .systemBlue
    }

    private func configureLayout() {
        contentView.backgroundColor = .secondarySystemBackground
        contentView.layer.cornerRadius = 18
        contentView.layer.masksToBounds = true

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 7)

        coverView.image = UIImage(systemName: "book.fill")
        coverView.contentMode = .scaleAspectFit
        coverView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.numberOfLines = 2
        titleLabel.textAlignment = .left

        genreLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        genreLabel.textColor = .secondaryLabel
        genreLabel.adjustsFontForContentSizeCategory = true
        genreLabel.textAlignment = .left

        badgeLabel.font = .systemFont(ofSize: 11, weight: .bold)
        badgeLabel.adjustsFontForContentSizeCategory = true

        let stack = UIStackView(arrangedSubviews: [coverView, titleLabel, genreLabel, badgeLabel])
        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 7
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            coverView.heightAnchor.constraint(equalToConstant: 92),
            coverView.widthAnchor.constraint(equalTo: stack.widthAnchor),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -14)
        ])
    }
}

struct FeaturedBooksCollectionView: UIViewRepresentable {
    let books: [APIBook]
    let language: String
    let onSelect: (APIBook) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 164, height: 218)
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(BookCoverCollectionCell.self, forCellWithReuseIdentifier: BookCoverCollectionCell.reuseIdentifier)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = context.coordinator
        collectionView.delegate = context.coordinator
        return collectionView
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.parent = self
        collectionView.reloadData()
    }

    final class Coordinator: NSObject, UICollectionViewDataSource, UICollectionViewDelegate {
        var parent: FeaturedBooksCollectionView

        init(parent: FeaturedBooksCollectionView) {
            self.parent = parent
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            parent.books.count
        }

        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: BookCoverCollectionCell.reuseIdentifier, for: indexPath) as? BookCoverCollectionCell else {
                return UICollectionViewCell()
            }
            cell.configure(with: parent.books[indexPath.item], language: parent.language)
            return cell
        }

        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            parent.onSelect(parent.books[indexPath.item])
        }
    }
}

struct FeaturedBooksView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @State private var selectedBook: APIBook?

    private var featuredBooks: [APIBook] {
        viewModel.books.sorted { $0.borrow_count > $1.borrow_count }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                if featuredBooks.isEmpty {
                    ContentUnavailableView("Кітаптар жоқ", systemImage: "books.vertical")
                        .padding(.top, 80)
                } else {
                    VStack(alignment: .leading, spacing: 22) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Сөре")
                                .font(.system(size: 36, weight: .black))
                            Text("UICollectionView, API және жанрлар витринасы")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)

                        FeaturedBooksCollectionView(
                            books: featuredBooks,
                            language: viewModel.selectedLanguage,
                            onSelect: { selectedBook = $0 }
                        )
                        .frame(height: 242)

                        if !viewModel.publicBooks.isEmpty {
                            publicBooksPanel
                                .padding(.horizontal)
                        }

                        genresPanel
                            .padding(.horizontal)
                    }
                    .padding(.vertical, 18)
                }
            }
            .background(Color(.systemBackground))
            .navigationTitle("")
            .navigationBarHidden(true)
            .sheet(item: $selectedBook) { book in
                NavigationView {
                    BookDetailView(book: book, viewModel: viewModel)
                }
            }
        }
    }

    private var groupedGenres: [(name: String, count: Int)] {
        Dictionary(grouping: viewModel.books, by: \.genre)
            .map { ($0.key, $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    private var publicBooksPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Open Library API")
                .font(.title3.weight(.black))

            VStack(spacing: 0) {
                ForEach(viewModel.publicBooks.prefix(5)) { book in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(book.title)
                            .font(.headline)
                            .lineLimit(2)
                        Text("\(book.authorText) · \(book.yearText)")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)

                    if book.id != viewModel.publicBooks.prefix(5).last?.id {
                        Divider()
                    }
                }
            }
            .padding(.horizontal, 16)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var genresPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Жанрлар")
                .font(.title3.weight(.black))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(groupedGenres, id: \.name) { item in
                    HStack {
                        Label(item.name, systemImage: "square.grid.2x2.fill")
                            .font(.caption.weight(.bold))
                            .lineLimit(1)
                        Spacer()
                        Text("\(item.count)")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AppTheme.primary)
                    }
                    .padding(12)
                    .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }
}
