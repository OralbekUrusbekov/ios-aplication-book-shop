import SwiftUI

struct StatisticsView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @State private var showingGenreBreakdown = false
    
    var stats: LibraryStats {
        viewModel.calculateStatistics()
    }
    
    var genreCounts: [String: Int] {
        var counts: [String: Int] = [:]
        for book in viewModel.getAllBooks() {
            counts[book.getGenre(), default: 0] += 1
        }
        return counts
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                   
                    HStack {
                        StatCard(title: "Барлығы", value: "\(stats.totalItems)", icon: "books.vertical", color: .blue)
                        StatCard(title: "Қолжетімді", value: "\(stats.availableItems)", icon: "checkmark.circle", color: .green)
                        StatCard(title: "Алынған", value: "\(stats.borrowedItems)", icon: "book", color: .orange)
                    }
                    
                    // Additional Stats
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Қосымша статистика")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        HStack {
                            Image(systemName: "arrow.left.arrow.right")
                                .foregroundColor(.purple)
                            Text("Жалпы сатып алыну: \(stats.totalBorrowCount)")
                            Spacer()
                        }
                        .padding()
                        .background(Color.purple.opacity(0.1))
                        .cornerRadius(10)
                        
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("Ең танымал жанр: \(stats.mostBorrowedGenre)")
                            Spacer()
                        }
                        .padding()
                        .background(Color.yellow.opacity(0.1))
                        .cornerRadius(10)
                        
                        // Animation example
                        Button(action: {
                            withAnimation(.easeInOut) {
                                showingGenreBreakdown.toggle()
                            }
                        }) {
                            HStack {
                                Text("Жанрлар бойынша бөлініс")
                                Image(systemName: showingGenreBreakdown ? "chevron.up" : "chevron.down")
                            }
                            .foregroundColor(.blue)
                        }
                        
                        if showingGenreBreakdown {
                            GenreBreakdownView(genreCounts: genreCounts)
                                .transition(.opacity)
                        }
                    }
                    .padding()
                }
                .padding()
            }
            .navigationTitle("Статистика")
            .navigationBarItems(trailing: Button("Жабу") {
                // This will be handled by the sheet dismissal
            })
        }
    }
}
