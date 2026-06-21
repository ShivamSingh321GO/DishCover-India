import SwiftUI

struct DishListView: View {
    let state: StateRegion
    @EnvironmentObject var viewModel: AppViewModel

    private var stateBaseColor: Color {
        switch state.id {
        case "PB": return Color(hex: "E9C46A") ?? .orange
        case "WB": return Color(hex: "F2C4A2") ?? .pink
        case "GJ": return Color(hex: "FFB300") ?? .yellow
        case "TN": return .red
        default:
            let seed = state.id.utf8.reduce(0) { $0 + Int($1) } * 17
            let hue = Double(seed % 360) / 360.0
            return Color(hue: hue, saturation: 0.6, brightness: 0.85)
        }
    }

    private var stateDishes: [Dish] {
        viewModel.dishes(for: state.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Top Info Message: Dynamic Game Scene Availability
                let dishesWithGame = stateDishes.filter { !$0.steps.isEmpty }
                
                if dishesWithGame.isEmpty && !stateDishes.isEmpty {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .font(.subheadline)
                            .foregroundColor(stateBaseColor)
                        
                        Text("GameScene is not available for \(state.name) and its dishes currently")
                            .font(.subheadline.italic())
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 4)
                } else if !dishesWithGame.isEmpty {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .font(.subheadline)
                            .foregroundColor(stateBaseColor)
                        
                        let dishNames = dishesWithGame.map { $0.name }.joined(separator: " and ")
                        Text("The GameScene is only available for the \(dishNames) dish")
                            .font(.subheadline.italic())
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 4)
                }

                
                if stateDishes.isEmpty {
                    VStack(spacing: 20) {
                        Spacer().frame(height: 50)
                        Image(systemName: "fork.knife.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(stateBaseColor)
                            .shadow(radius: 5)
                        
                        Text("Coming Soon!")
                            .font(.title2.bold())
                            .foregroundColor(.primary)
                        
                        Text("More authentic recipes from \(state.name) will be added in future updates. Stay tuned!")
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        Spacer().frame(height: 50)
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(stateDishes) { dish in
                            Button(action: {
                                viewModel.navigationPath.append(.dishDetail(dish))
                            }) {
                                DishRowView(dish: dish)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(ScalePressButtonStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .navigationTitle(state.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    withAnimation {
                        viewModel.navigationPath.removeAll()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                        Text("Map")
                    }
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                MuteButton()
                    .scaleEffect(0.8) // Slightly smaller for the toolbar
            }
        }
        .background(stateBaseColor.opacity(0.12).ignoresSafeArea())
    }
}
