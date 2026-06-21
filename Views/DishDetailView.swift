import SwiftUI

struct DishDetailView: View {
    let dish: Dish
    @EnvironmentObject var viewModel: AppViewModel
    
    private var stateBaseColor: Color {
        switch dish.stateID {
        case "PB": return Color(hex: "E9C46A") ?? .orange
        case "WB": return Color(hex: "F2C4A2") ?? .pink
        case "GJ": return Color(hex: "FFB300") ?? .yellow
        case "TN": return .red
        default: return .accentColor
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Group {
                    if dish.id == "chicken-curry" {
                        PlateDishImage(dishImageName: "raw-chickencurry", size: 160, dishScale: 0.8, dishOffsetY: -4)
                            .frame(maxWidth: .infinity)
                            .frame(height: 180)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.4))
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    } else if dish.imageName == "fork.knife" {
                        ZStack {
                            Color.white.opacity(0.4)
                            Image(systemName: "fork.knife")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.6))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .padding(.vertical, 10)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    } else {
                        Image(dish.imageName)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: .infinity)
                            .frame(height: 180)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.4))
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                }
                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 5)

                Text(dish.name)
                    .font(.title.bold())

                Text(dish.subtitle)
                    .font(.headline)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 8) {
                    Text("History")
                        .font(.headline)
                    Text(dish.history)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Ingredients")
                        .font(.headline)

                    ForEach(dish.ingredients, id: \.self) { item in
                        Label(item, systemImage: "leaf")
                            .font(.subheadline)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if !dish.steps.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Steps to Cook")
                            .font(.headline)
                        
                        ForEach(Array(dish.steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.caption.bold())
                                    .foregroundColor(.white)
                                    .frame(width: 22, height: 22)
                                    .background(stateBaseColor)
                                    .clipShape(Circle())
                                
                                Text(step.instruction)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if dish.steps.isEmpty {
                    // Message for dishes without game steps instead of "Let's Cook" button
                    VStack(alignment: .center, spacing: 12) {
                        Divider()
                            .padding(.vertical, 8)
                        
                        HStack(spacing: 8) {
                            Image(systemName: "gamecontroller.slash.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.secondary.opacity(0.7))
                            
                            Text("Gaming scene is not implemented for this dish yet.")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(Color.secondary.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.top, 8)
                } else {
                    Button(action: {
                        viewModel.navigationPath.append(.cooking(dish))
                    }) {
                        Text("Let's Cook")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryActionButtonStyle())
                    .padding(.top, 8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .navigationTitle("Dish Detail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                MuteButton()
                    .scaleEffect(0.8) // Consistent scale for toolbar
            }
        }
        .background(stateBaseColor.opacity(0.12).ignoresSafeArea())
    }
}
