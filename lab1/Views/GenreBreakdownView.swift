import SwiftUI

struct GenreBreakdownView: View {
    let genreCounts: [String: Int]

    private var maxCount: Int {
        max(genreCounts.values.max() ?? 1, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(genreCounts.keys.sorted()), id: \.self) { genre in
                let count = genreCounts[genre] ?? 0
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(genre)
                            .font(.subheadline.weight(.bold))
                        Spacer()
                        Text("\(count) кітап")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    GeometryReader { proxy in
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(AppTheme.softSurface)
                            .overlay(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .fill(AppTheme.primary)
                                    .frame(width: proxy.size.width * CGFloat(count) / CGFloat(maxCount))
                            }
                    }
                    .frame(height: 10)
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
