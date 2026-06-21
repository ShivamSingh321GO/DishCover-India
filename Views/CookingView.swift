import SwiftUI
import SpriteKit

struct CookingView: View {
    let dish: Dish
    var onBackToMap: (() -> Void)?
    @Environment(\.dismiss) private var dismiss

    @State private var scene: CookingScene
    @StateObject private var viewModel = CookingViewModel()
    @State private var isCookingCompleted = false
    @State private var showDragDisclaimer = true
    
    init(dish: Dish, onBackToMap: (() -> Void)? = nil) {
        self.dish = dish
        self.onBackToMap = onBackToMap
        let newScene = CookingScene(
            size: CGSize(width: 1080, height: 1920),
            dishName: dish.name,
            stateID: dish.stateID
        )
        newScene.scaleMode = .resizeFill
        _scene = State(initialValue: newScene)
    }

    var body: some View {
        ZStack(alignment: .top) {
            if dish.steps.isEmpty {
                // Placeholder for dishes without game steps
                Color.black.opacity(0.8)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Image(dish.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .cornerRadius(20)
                        .shadow(radius: 10)
                    
                    Text("GameScene is not available for this Dish")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            } else {
                SpriteView(scene: scene)
                    .ignoresSafeArea()
                
                // Instruction Board Overlay and Success Message
                VStack(spacing: 64) {
                    CookingInstructionBoard(viewModel: viewModel)
                    
                    if !viewModel.successMessage.isEmpty {
                        HStack(spacing: 8) {
                            Text(viewModel.successMessage)
                                .font(.title3.bold())
                                .foregroundColor(.green)
                            
                            Image(systemName: "hands.clap.fill")
                                .font(.title3.bold())
                                .foregroundColor(.yellow) // Golden yellow for the clap icon
                                .symbolEffect(.bounce, value: !viewModel.successMessage.isEmpty)
                        }
                        .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 1)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .bottom)),
                            removal: .opacity.combined(with: .scale(scale: 0.8))
                        ))
                    }
                }
                .padding(.top, 80)
                
                // Drag & Drop Disclaimer
                if showDragDisclaimer {
                    VStack(spacing: 8) {
                        Image(systemName: "hand.draw.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                        
                        Text("Drag and drop the items to cook and follow the instructions")
                            .font(.headline.bold())
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.vertical, 20)
                    .background {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.black.opacity(0.75))
                            .shadow(radius: 10)
                    }
                    .padding(.top, 400) // Increased from 240 to move it well below the instruction board
                    .transition(.asymmetric(insertion: .opacity, removal: .scale.combined(with: .opacity)))
                    .onAppear {
                        // Vanish after 5 seconds
                        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                            withAnimation(.easeIn(duration: 0.5)) {
                                showDragDisclaimer = false
                            }
                        }
                    }
                }
                
                if isCookingCompleted {
                    CookingCompletionOverlay(
                        dishName: dish.name,
                        dishImageName: dish.stateID == "WB" ? "Rasgulla-final" : "raw-chickencurry",
                        onPlayAgain: resetGame,
                        onBackToMap: {
                            if let onBackToMap = onBackToMap {
                                onBackToMap()
                            } else {
                                dismiss()
                            }
                        }
                    )
                }
            }
            
            // Custom Controls
            VStack {
                HStack(spacing: 16) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2.bold())
                            .foregroundColor(.black.opacity(0.6))
                            .padding(12)
                            .background(.white.opacity(0.8))
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                    
                    MuteButton()
                    
                    Spacer()
                }
                .padding(.leading, 16)
                .padding(.top, 16)
                
                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.dishName = dish.name
            scene.viewModel = viewModel
            // Force update to ensure initial state is shown
            scene.showCurrentStep()
            setupSceneCallback()
            
            if dish.stateID == "PB" {
                AudioManager.shared.playLoopingTrack(named: "Punjab-audio")
            } else if dish.stateID == "WB" {
                AudioManager.shared.playLoopingTrack(named: "bengal-audio")
            }
        }
        .onDisappear {
            AudioManager.shared.playLoopingTrack(named: "Home-screen-audio")
        }
        .background(NavigationGestureDisabler())
    }

    private func setupSceneCallback() {
        scene.onCookingComplete = {
            DispatchQueue.main.async {
                withAnimation {
                    self.isCookingCompleted = true
                }
            }
        }
    }
    
    private func resetGame() {
        withAnimation {
            isCookingCompleted = false
        }
        
        // Use the new scene reset method
        scene.resetScene()
        
        // Reset ViewModel
        viewModel.reset()
        viewModel.dishName = dish.name
        
        // Force update to ensure initial state is shown
        scene.showCurrentStep()
    }
}

struct NavigationGestureDisabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIViewController()
        DispatchQueue.main.async {
            vc.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        }
        return vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

#Preview {
    NavigationStack {
        CookingView(
            dish: Dish(
                id: "chicken-curry",
                stateID: "PB",
                name: "Chicken Curry",
                imageName: "chopped-rawchicken",
                subtitle: "Creamy tomato-based Punjabi curry",
                history: "Preview",
                ingredients: ["Chicken", "Tomato"],
                steps: []
            ),
            onBackToMap: {
                print("Back to Map tapped")
            }
        )
    }
}
