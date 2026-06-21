import SwiftUI

struct DishRowView: View {
    let dish: Dish

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if dish.id == "chicken-curry" {
                    PlateDishImage(dishImageName: "raw-chickencurry", size: 64, dishScale: 0.78, dishOffsetY: -2)
                } else if dish.imageName == "fork.knife" {
                    ZStack {
                        Color(.systemGray5)
                        Image(systemName: "fork.knife")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                } else {
                    Image(dish.imageName)
                        .resizable()
                        .scaledToFill()
                }
            }
            .frame(width: 64, height: 64)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(dish.name)
                .font(.headline)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}
