import SwiftUI

struct CookingCompletionOverlay: View {
    let dishName: String
    let dishImageName: String
    let onPlayAgain: () -> Void
    let onBackToMap: () -> Void
    @State private var isVisible = false
    
    var body: some View {
        ZStack {
            // rest of background
            Color.black.opacity(0.4)
                .background(.ultraThinMaterial)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                if dishImageName == "Rasgulla-final" {
                    Image("Rasgulla-final")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 220, height: 220)
                        .shadow(radius: 10)
                } else {
                    PlateDishImage(dishImageName: dishImageName, size: 220, dishScale: 0.82, dishOffsetY: -6)
                        .shadow(radius: 10)
                }
                
                // Title
                Text("Your \(dishName) is ready to eat")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                
                VStack(spacing: 12) {
                    // Play Again Button
                    Button(action: onPlayAgain) {
                        Text("Play Again")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.blue)
                            .cornerRadius(12)
                            .shadow(radius: 4)
                    }
                    
                    // Back to Map Button
                    Button(action: onBackToMap) {
                        Text("Back to Map")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
                .frame(width: 200)
            }
            .padding(40)
            .background(Color(UIColor.systemBackground))
            .cornerRadius(20)
            .shadow(radius: 20)
            .padding() // Padding from screen edges
            .scaleEffect(isVisible ? 1.0 : 0.8)
            .opacity(isVisible ? 1.0 : 0.0)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0)) {
                    isVisible = true
                }
            }
        }
    }
}

#Preview {
    CookingCompletionOverlay(dishName: "Rasgulla", dishImageName: "Rasgulla-final", onPlayAgain: {}, onBackToMap: {})
}
