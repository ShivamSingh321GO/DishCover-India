import SwiftUI

struct PlateDishImage: View {
    let dishImageName: String
    let size: CGFloat
    let dishScale: CGFloat
    let dishOffsetY: CGFloat
    
    init(dishImageName: String, size: CGFloat, dishScale: CGFloat = 0.82, dishOffsetY: CGFloat = -4) {
        self.dishImageName = dishImageName
        self.size = size
        self.dishScale = dishScale
        self.dishOffsetY = dishOffsetY
    }
    
    var body: some View {
        ZStack {
            Image("plate")
                .resizable()
                .scaledToFit()
            Image(dishImageName)
                .resizable()
                .scaledToFit()
                .frame(width: size * dishScale, height: size * dishScale)
                .offset(y: dishOffsetY)
        }
        .frame(width: size, height: size)
    }
}
