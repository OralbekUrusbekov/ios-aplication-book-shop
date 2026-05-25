import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @StateObject private var authManager = AuthManager.shared

    private let languages = [
        ("kk", "Қазақша"),
        ("ru", "Русский"),
        ("en", "English")
    ]

    private var purchasedCount: Int {
        viewModel.books.filter { $0.is_borrowed }.count
    }

    private var myBooksCount: Int {
        guard let userId = authManager.currentUser?.id else { return 0 }
        return viewModel.books.filter { $0.owner_id == userId }.count
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    profileHeader
                    languagePanel
                    accountStats
                    demoPanel
                    logoutButton
                }
                .padding(.horizontal)
                .padding(.top, 18)
                .padding(.bottom, 30)
            }
            .background(Color(.systemBackground))
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }

    private var profileHeader: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(AppTheme.primary.opacity(0.13))
                    Text(String((authManager.currentUser?.full_name ?? "P").prefix(1)).uppercased())
                        .font(.system(size: 34, weight: .black))
                        .foregroundStyle(AppTheme.primary)
                }
                .frame(width: 82, height: 82)

                VStack(alignment: .leading, spacing: 6) {
                    Text(authManager.currentUser?.full_name ?? "User")
                        .font(.system(size: 26, weight: .black))
                        .lineLimit(2)
                    Text("@\(authManager.currentUser?.username ?? "user")")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }

            Text(viewModel.localizedString("account"))
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.primary)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(AppTheme.primary.opacity(0.12), in: Capsule())
        }
    }

    private var languagePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(viewModel.localizedString("language"), systemImage: "globe")
                .font(.headline)

            Picker(viewModel.localizedString("language"), selection: $viewModel.selectedLanguage) {
                ForEach(languages, id: \.0) { language in
                    Text(language.1).tag(language.0)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(18)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var accountStats: some View {
        HStack(spacing: 12) {
            ProfileMetric(title: viewModel.localizedString("catalog"), value: "\(viewModel.books.count)", icon: "books.vertical.fill", color: AppTheme.primary)
            ProfileMetric(title: viewModel.localizedString("my_books"), value: "\(myBooksCount)", icon: "person.badge.plus", color: AppTheme.success)
            ProfileMetric(title: viewModel.localizedString("i_bought"), value: "\(purchasedCount)", icon: "bag.fill", color: AppTheme.warning)
        }
    }

    private var demoPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.localizedString("technical_demo"))
                .font(.title3.weight(.black))

            VStack(spacing: 0) {
                NavigationLink(destination: UIKitBookTableScreen(viewModel: viewModel)) {
                    SettingsRow(icon: "list.bullet.rectangle", title: "UITableView", subtitle: "custom cell, section, swipe delete")
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 54)

                NavigationLink(destination: FeaturedBooksView(viewModel: viewModel)) {
                    SettingsRow(icon: "square.grid.2x2.fill", title: "UICollectionView және API", subtitle: "grid, custom cell, Open Library")
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private var logoutButton: some View {
        Button {
            authManager.logout()
        } label: {
            Label(viewModel.localizedString("logout"), systemImage: "arrow.right.square.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
        }
        .buttonStyle(.bordered)
        .tint(AppTheme.danger)
    }
}

private struct ProfileMetric: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(color)
            Text(value)
                .font(.title2.weight(.black))
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppTheme.primary)
                .frame(width: 40, height: 40)
                .background(AppTheme.primary.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 13)
    }
}
