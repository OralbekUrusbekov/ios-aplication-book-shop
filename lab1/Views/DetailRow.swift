import SwiftUI

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 30)
                .foregroundColor(.blue)
            Text(title + ":")
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .bold()
        }
        .padding(.horizontal)
    }
}
