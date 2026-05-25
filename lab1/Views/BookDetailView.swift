import SwiftUI

struct BookDetailView: View {
    let book: APIBook
    @ObservedObject var viewModel: LibraryViewModel
    @StateObject private var authManager = AuthManager.shared

    @State private var rating = 5
    @State private var comment = ""
    @State private var showingEditSheet = false

    private var currentBook: APIBook {
        viewModel.books.first { $0.id == book.id } ?? book
    }

    private var isOwner: Bool {
        guard let bookOwnerId = currentBook.owner_id, let currentUserId = authManager.currentUser?.id else {
            return false
        }
        return bookOwnerId == currentUserId
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                hero
                actionPanel
                detailsPanel
                reviewsPanel
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isOwner {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingEditSheet = true
                    } label: {
                        Image(systemName: "pencil")
                    }
                    .accessibilityLabel(viewModel.localizedString("edit_book"))
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditBookView(book: currentBook, viewModel: viewModel)
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 18) {
                BookCoverView(book: currentBook, width: 132, height: 190)

                VStack(alignment: .leading, spacing: 10) {
                    Text(currentBook.getTitle(lang: viewModel.selectedLanguage))
                        .font(.system(size: 28, weight: .black))
                        .lineLimit(4)

                    Text(currentBook.getAuthor(lang: viewModel.selectedLanguage))
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Text(currentBook.genre)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(AppTheme.primary.opacity(0.12), in: Capsule())

                        if isOwner {
                            Label(viewModel.localizedString("your_book"), systemImage: "person.crop.circle.badge.checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AppTheme.success)
                        }
                    }

                    Spacer(minLength: 0)
                }
            }

            HStack(spacing: 10) {
                DetailMetric(icon: "doc.text.fill", title: viewModel.localizedString("pages"), value: "\(currentBook.page_count)")
                DetailMetric(icon: "bag.fill", title: viewModel.localizedString("sales"), value: "\(currentBook.borrow_count)")
                DetailMetric(icon: "star.fill", title: viewModel.localizedString("review_count"), value: "\(currentBook.reviews?.count ?? 0)")
            }
        }
        .padding(.top, 12)
    }

    @ViewBuilder
    private var actionPanel: some View {
        if isOwner {
            VStack(spacing: 12) {
                Button {
                    showingEditSheet = true
                } label: {
                    Label(viewModel.localizedString("edit_book"), systemImage: "pencil")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)

                Button(role: .destructive) {
                    Task { await viewModel.deleteBook(byId: currentBook.id) }
                } label: {
                    Label(viewModel.localizedString("delete"), systemImage: "trash")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                }
                .buttonStyle(.bordered)
            }
            .padding(16)
            .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        } else {
            Button {
                Task {
                    if currentBook.is_borrowed {
                        await viewModel.returnBook(byId: currentBook.id)
                    } else {
                        await viewModel.borrowBook(byId: currentBook.id)
                    }
                }
            } label: {
                Label(
                    currentBook.is_borrowed ? viewModel.localizedString("return") : viewModel.localizedString("borrow"),
                    systemImage: currentBook.is_borrowed ? "arrow.uturn.left.circle.fill" : "bag.fill"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(currentBook.is_borrowed ? AppTheme.success : AppTheme.primary)
        }
    }

    private var detailsPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(viewModel.localizedString("book_about"))
                .font(.title3.weight(.black))

            VStack(spacing: 0) {
                DetailLine(title: viewModel.localizedString("genre"), value: currentBook.genre)
                Divider()
                DetailLine(title: viewModel.localizedString("author"), value: currentBook.getAuthor(lang: viewModel.selectedLanguage))
                Divider()
                DetailLine(title: viewModel.localizedString("status"), value: currentBook.is_borrowed ? viewModel.localizedString("borrowed") : viewModel.localizedString("on_sale"))
            }
            .padding(16)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var reviewsPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(viewModel.localizedString("reviews"))
                    .font(.title3.weight(.black))
                Spacer()
                Text("\(currentBook.reviews?.count ?? 0)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(AppTheme.softSurface, in: Capsule())
            }

            if let reviews = currentBook.reviews, !reviews.isEmpty {
                ForEach(reviews) { review in
                    ReviewCard(review: review)
                }
            } else {
                Text(viewModel.localizedString("no_reviews"))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }

            if !isOwner {
                VStack(alignment: .leading, spacing: 14) {
                    Text(viewModel.localizedString("leave_review"))
                        .font(.headline)

                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { index in
                            Image(systemName: index <= rating ? "star.fill" : "star")
                                .font(.title3)
                                .foregroundStyle(AppTheme.warning)
                                .onTapGesture { rating = index }
                        }
                    }

                    TextField(viewModel.localizedString("write_short_review"), text: $comment, axis: .vertical)
                        .lineLimit(2...4)
                        .padding(14)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    Button {
                        Task {
                            await viewModel.addReview(bookId: currentBook.id, rating: rating, comment: comment)
                            comment = ""
                        }
                    } label: {
                        Text(viewModel.localizedString("save"))
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                    .disabled(comment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(16)
                .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
        }
    }
}

private struct DetailMetric: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.primary)
            Text(value)
                .font(.headline.weight(.black))
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct DetailLine: View {
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            Spacer(minLength: 18)
            Text(value)
                .font(.subheadline.weight(.bold))
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 11)
    }
}

private struct ReviewCard: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 3) {
                    ForEach(1...5, id: \.self) { index in
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(index <= review.rating ? AppTheme.warning : Color(.tertiaryLabel))
                    }
                }
                Spacer()
                Text(review.created_at)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Text(review.comment)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineSpacing(3)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
