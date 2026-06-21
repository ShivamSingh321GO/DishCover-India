import SpriteKit

public final class InstructionBoardNode: SKNode {
    private let backgroundNode: SKShapeNode
    private let titleLabel: SKLabelNode
    private let instructionLabel: SKLabelNode
    private let checklistContainer: SKNode
    
    private var boardWidth: CGFloat = 600
    private var boardHeight: CGFloat = 220
    private let cornerRadius: CGFloat = 24
    
    // Colors
    private let backgroundColor = SKColor(red: 0.98, green: 0.96, blue: 0.93, alpha: 0.95) // Soft light cream
    private let titleColor = SKColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
    private let instructionColor = SKColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0)
    private let checklistColor = SKColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
    
    init(size: CGSize) {
        self.boardWidth = size.width
        self.boardHeight = size.height
        
        // 1. Background
        let rect = CGRect(x: -boardWidth/2, y: -boardHeight/2, width: boardWidth, height: boardHeight)
        backgroundNode = SKShapeNode(rect: rect, cornerRadius: cornerRadius)
        backgroundNode.fillColor = backgroundColor
        backgroundNode.strokeColor = SKColor(white: 0.8, alpha: 0.5)
        backgroundNode.lineWidth = 1
        // Add shadow effect (simple separate node or shader, but let's keep it simple with alpha stroke)
        
        // 2. Title
        titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.fontSize = 28
        titleLabel.fontColor = titleColor
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .top
        titleLabel.position = CGPoint(x: 0, y: boardHeight/2 - 24)
        
        // 3. Main Instruction
        instructionLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        instructionLabel.fontSize = 20
        instructionLabel.fontColor = instructionColor
        instructionLabel.horizontalAlignmentMode = .center
        instructionLabel.verticalAlignmentMode = .top
        instructionLabel.numberOfLines = 2
        instructionLabel.preferredMaxLayoutWidth = boardWidth - 40
        instructionLabel.position = CGPoint(x: 0, y: titleLabel.position.y - 40)
        
        // 4. Checklist Container
        checklistContainer = SKNode()
        checklistContainer.position = CGPoint(x: -boardWidth/2 + 30, y: instructionLabel.position.y - 60)
        
        super.init()
        
        // Hierarchy
        addChild(backgroundNode)
        backgroundNode.addChild(titleLabel)
        backgroundNode.addChild(instructionLabel)
        backgroundNode.addChild(checklistContainer)
        
        // Initial state
        self.alpha = 0
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func resize(to size: CGSize) {
        self.boardWidth = size.width
        self.boardHeight = size.height
        
        // Update background
        let rect = CGRect(x: -boardWidth/2, y: -boardHeight/2, width: boardWidth, height: boardHeight)
        backgroundNode.path = CGPath(roundedRect: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
        
        // Update layout
        titleLabel.position = CGPoint(x: 0, y: boardHeight/2 - 24)
        instructionLabel.position = CGPoint(x: 0, y: titleLabel.position.y - 40)
        instructionLabel.preferredMaxLayoutWidth = boardWidth - 40
        checklistContainer.position = CGPoint(x: -boardWidth/2 + 30, y: instructionLabel.position.y - 60)
    }
    
    func configure(dishName: String) {
        titleLabel.text = dishName
    }
    
    func update(instruction: String, checklist: [String] = []) {
        // Animate update
        let fadeOut = SKAction.fadeOut(withDuration: 0.15)
        let updateBlock = SKAction.run { [weak self] in
            guard let self = self else { return }
            
            // Update Main Instruction
            self.instructionLabel.text = instruction
            
            // Update Checklist
            self.checklistContainer.removeAllChildren()
            
            for (index, item) in checklist.enumerated() {
                let itemNode = SKLabelNode(fontNamed: "AvenirNext-Medium")
                itemNode.text = "• " + item
                itemNode.fontSize = 16
                itemNode.fontColor = self.checklistColor
                itemNode.horizontalAlignmentMode = .left
                itemNode.verticalAlignmentMode = .top
                itemNode.position = CGPoint(x: 0, y: CGFloat(index) * -24)
                self.checklistContainer.addChild(itemNode)
            }
        }
        let fadeIn = SKAction.fadeIn(withDuration: 0.2)
        let scalePulse = SKAction.sequence([
            SKAction.scale(to: 1.02, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        
        // Run animation on content
        let contentAction = SKAction.sequence([fadeOut, updateBlock, fadeIn])
        instructionLabel.run(contentAction)
        checklistContainer.run(contentAction)
        
        // Run subtle pulse on board
        run(scalePulse)
    }
    
    func show() {
        self.run(SKAction.fadeIn(withDuration: 0.3))
    }
    
    func hide() {
        self.run(SKAction.fadeOut(withDuration: 0.3))
    }
}
