import SwiftUI
import UIKit

final class UIKitBookCell: UITableViewCell {
    static let reuseIdentifier = "UIKitBookCell"

    private let coverView = UIImageView()
    private let titleLabel = UILabel()
    private let authorLabel = UILabel()
    private let metaLabel = UILabel()
    private let countLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureLayout()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureLayout()
    }

    func configure(with book: APIBook, language: String) {
        titleLabel.text = book.getTitle(lang: language)
        authorLabel.text = book.getAuthor(lang: language)
        metaLabel.text = "\(book.genre) · \(book.page_count) бет"
        countLabel.text = "\(book.borrow_count)"
        coverView.tintColor = book.is_borrowed ? .systemRed : .systemGreen
    }

    private func configureLayout() {
        accessoryType = .disclosureIndicator
        selectionStyle = .default

        coverView.image = UIImage(systemName: "book.closed.fill")
        coverView.contentMode = .scaleAspectFit
        coverView.backgroundColor = .secondarySystemBackground
        coverView.layer.cornerRadius = 8
        coverView.clipsToBounds = true
        coverView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.numberOfLines = 2

        authorLabel.font = .preferredFont(forTextStyle: .subheadline)
        authorLabel.textColor = .secondaryLabel
        authorLabel.adjustsFontForContentSizeCategory = true

        metaLabel.font = .preferredFont(forTextStyle: .caption1)
        metaLabel.textColor = .secondaryLabel
        metaLabel.adjustsFontForContentSizeCategory = true

        countLabel.font = .preferredFont(forTextStyle: .caption1)
        countLabel.textColor = .secondaryLabel
        countLabel.textAlignment = .right

        let textStack = UIStackView(arrangedSubviews: [titleLabel, authorLabel, metaLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.translatesAutoresizingMaskIntoConstraints = false

        let row = UIStackView(arrangedSubviews: [coverView, textStack, countLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(row)

        NSLayoutConstraint.activate([
            coverView.widthAnchor.constraint(equalToConstant: 54),
            coverView.heightAnchor.constraint(equalToConstant: 74),
            countLabel.widthAnchor.constraint(equalToConstant: 32),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }
}

final class BookTableViewController: UITableViewController {
    var viewModel: LibraryViewModel?
    var language = "kk"
    var books: [APIBook] = [] {
        didSet {
            rebuildSections()
            tableView.reloadData()
        }
    }

    private var sections: [(title: String, books: [APIBook])] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIKit Table"
        tableView.register(UIKitBookCell.self, forCellReuseIdentifier: UIKitBookCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 92
        tableView.backgroundColor = .systemBackground
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].books.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].title
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UIKitBookCell.reuseIdentifier, for: indexPath) as? UIKitBookCell else {
            return UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        }
        cell.configure(with: sections[indexPath.section].books[indexPath.row], language: language)
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let viewModel else { return }
        let book = sections[indexPath.section].books[indexPath.row]
        let detail = UIHostingController(rootView: BookDetailView(book: book, viewModel: viewModel))
        navigationController?.pushViewController(detail, animated: true)
    }

    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let book = sections[indexPath.section].books[indexPath.row]
        let delete = UIContextualAction(style: .destructive, title: "Өшіру") { [weak self] _, _, completion in
            Task { @MainActor in
                await self?.viewModel?.deleteBook(byId: book.id)
                completion(true)
            }
        }
        delete.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [delete])
    }

    private func rebuildSections() {
        let available = books.filter { !$0.is_borrowed }
        let borrowed = books.filter { $0.is_borrowed }
        sections = [
            ("Бос кітаптар", available),
            ("Алынған кітаптар", borrowed)
        ].filter { !$0.books.isEmpty }
    }
}

struct UIKitBookTableScreen: UIViewControllerRepresentable {
    @ObservedObject var viewModel: LibraryViewModel

    func makeUIViewController(context: Context) -> UINavigationController {
        let controller = BookTableViewController(style: .insetGrouped)
        controller.viewModel = viewModel
        controller.language = viewModel.selectedLanguage
        controller.books = viewModel.books
        return UINavigationController(rootViewController: controller)
    }

    func updateUIViewController(_ navigationController: UINavigationController, context: Context) {
        guard let controller = navigationController.viewControllers.first as? BookTableViewController else {
            return
        }
        controller.viewModel = viewModel
        controller.language = viewModel.selectedLanguage
        controller.books = viewModel.books
    }
}
