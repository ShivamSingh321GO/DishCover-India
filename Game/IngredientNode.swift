import SpriteKit

final class IngredientNode: SKSpriteNode {
    let ingredientID: String
    var homePosition: CGPoint

    init(identifier: String, imageName: String, size: CGSize, homePosition: CGPoint) {
        self.ingredientID = identifier
        self.homePosition = homePosition

        let texture = SKTexture(imageNamed: imageName)
        super.init(texture: texture, color: .clear, size: size)

        name = "ingredient_\(identifier)"
        isUserInteractionEnabled = false
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
