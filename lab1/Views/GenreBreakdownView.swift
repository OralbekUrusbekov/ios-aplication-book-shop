import SwiftUI

struct GenreBreakdownView: View {
    let genreCounts: [String: Int]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(genreCounts.keys.sorted()), id: \.self) { genre in
                HStack {
                    Text(genre)
                    Spacer()
                    Text("\(genreCounts[genre] ?? 0) кітап")
                        .foregroundColor(.blue)
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}
