import SwiftUI

struct StatisticsView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @State private var showingGenreBreakdown = true

    private var stats: LibraryStats {
        viewModel.stats ?? LibraryStats(totalItems: 0, borrowedItems: 0, availableItems: 0, mostBorrowedGenre: "-", totalBorrowCount: 0)
    }

    private var genreCounts: [String: Int] {
        Dictionary(grouping: viewModel.books, by: \.genre).mapValues(\.count)
    }

    private var conversionRate: Int {
        guard stats.totalItems > 0 else { return 0 }
        return Int((Double(stats.borrowedItems) / Double(stats.totalItems) * 100).rounded())
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(title: viewModel.localizedString("total_items"), value: "\(stats.totalItems)", icon: "books.vertical.fill", color: AppTheme.primary)
                        StatCard(title: viewModel.localizedString("on_sale"), value: "\(stats.availableItems)", icon: "checkmark.circle.fill", color: AppTheme.success)
                        StatCard(title: viewModel.localizedString("borrowed"), value: "\(stats.borrowedItems)", icon: "bag.fill", color: AppTheme.warning)
                        StatCard(title: viewModel.localizedString("conversion"), value: "\(conversionRate)%", icon: "chart.line.uptrend.xyaxis", color: AppTheme.danger)
                    }

                    insightPanel

                    VStack(alignment: .leading, spacing: 14) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showingGenreBreakdown.toggle()
                            }
                        } label: {
                            HStack {
                                Text(viewModel.localizedString("genres"))
                                    .font(.title3.weight(.black))
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: showingGenreBreakdown ? "chevron.up" : "chevron.down")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)

                        if showingGenreBreakdown {
                            GenreBreakdownView(genreCounts: genreCounts)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
            .background(Color(.systemBackground))
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.localizedString("stats_title"))
                .font(.system(size: 36, weight: .black))
            Text(viewModel.localizedString("stats_subtitle"))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private var insightPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(viewModel.localizedString("summary"))
                .font(.title3.weight(.black))

            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 42, height: 42)
                    .background(AppTheme.primary.opacity(0.13), in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text("\(viewModel.localizedString("top_genre")): \(stats.mostBorrowedGenre)")
                        .font(.headline)
                    Text("\(viewModel.localizedString("total_sales")): \(stats.totalBorrowCount)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [AppTheme.primary.opacity(0.12), AppTheme.success.opacity(0.08), Color(.secondarySystemBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
    }
}
