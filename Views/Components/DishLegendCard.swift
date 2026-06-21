import SwiftUI

struct DishLegendCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dish categories")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .padding(.bottom, 4)
            
            LegendRow(color: Color(hex: "E9C46A") ?? .orange, title: "Spicy dishes")
            LegendRow(color: Color(hex: "F2C4A2") ?? .pink, title: "Sweet dishes")
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
    }
}

struct LegendRow: View {
    let color: Color
    let title: String
    
    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
                .shadow(color: color.opacity(0.5), radius: 2, x: 0, y: 1)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
            
            Text(title)
                .font(.body.weight(.medium))
                .foregroundStyle(.primary)
        }
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        DishLegendCard()
    }
}
