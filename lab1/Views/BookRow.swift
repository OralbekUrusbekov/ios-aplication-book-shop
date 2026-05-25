import SwiftUI

struct BookCoverView: View {
    let book: APIBook
    var width: CGFloat = 54
    var height: CGFloat = 78

    private var coverGradient: LinearGradient {
        let colors: [Color]
        switch book.genre.lowercased() {
        case let genre where genre.contains("драма") || genre.contains("drama"):
            colors = [AppTheme.warning.opacity(0.95), AppTheme.danger.opacity(0.75)]
        case let genre where genre.contains("тарих") || genre.contains("history"):
            colors = [AppTheme.success.opacity(0.95), AppTheme.primary.opacity(0.75)]
        default:
            colors = [AppTheme.primary.opacity(0.95), AppTheme.success.opacity(0.72)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var body: some View {
        Group {
            if let imgPath = book.image_url, let url = APIService.shared.getFullURL(for: imgPath) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AppTheme.softSurface)
                        .overlay(ProgressView().scaleEffect(0.75))
                }
            } else {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(coverGradient)
                    .overlay(alignment: .topLeading) {
                        VStack(alignment: .leading, spacing: 2) {
                            Capsule()
                                .fill(.white.opacity(0.72))
                                .frame(width: max(width * 0.38, 18), height: 3)
                            Capsule()
                                .fill(.white.opacity(0.45))
                                .frame(width: max(width * 0.28, 14), height: 3)
                        }
                        .padding(8)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: max(width * 0.26, 14), weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                            .padding(8)
                    }
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 7)
        .accessibilityHidden(true)
    }
}

struct BookRow: View {
    let book: APIBook
    let lang: String

    var body: some View {
        HStack(spacing: 14) {
            BookCoverView(book: book)

            VStack(alignment: .leading, spacing: 7) {
                Text(book.getTitle(lang: lang))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(book.getAuthor(lang: lang))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text(book.genre)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.primary.opacity(0.12), in: Capsule())

                    if book.page_count > 0 {
                        Label("\(book.page_count) бет", systemImage: "doc.text")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .labelStyle(.titleAndIcon)
                    }
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 7) {
                Image(systemName: book.is_borrowed ? "checkmark.circle.fill" : "bag.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(book.is_borrowed ? AppTheme.success : AppTheme.primary)

                Text("\(book.borrow_count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}
