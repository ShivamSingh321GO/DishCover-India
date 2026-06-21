import SpriteKit


final class CookingScene: SKScene {
    enum InteractionType {
        case drag
        case tap
    }

    struct CookingStep {
        let instruction: String
        let ingredientIdentifier: String
        let checklist: [String]
        let interactionType: InteractionType
        
        init(instruction: String, ingredientIdentifier: String, checklist: [String], interactionType: InteractionType = .drag) {
            self.instruction = instruction
            self.ingredientIdentifier = ingredientIdentifier
            self.checklist = checklist
            self.interactionType = interactionType
        }
    }

    private let dishName: String
    private let stateID: String

    weak var viewModel: CookingViewModel?
    private let cookingSurface = SKSpriteNode(imageNamed: "wokWithInduction")
    private let backgroundNode = SKSpriteNode(imageNamed: "BG-Cooking-Game")
    private let spiceBoxNode = SKSpriteNode(imageNamed: "spiceBox")
    private let corianderPowderNode = SKSpriteNode(imageNamed: "coriander-powder")
    private let bayLeavesNode = SKSpriteNode(imageNamed: "bay-leaves")
    private let clovesNode = SKSpriteNode(imageNamed: "cloves")
    private let saltNode = SKSpriteNode(imageNamed: "salt")
    private let redChillyPowderNode = SKSpriteNode(imageNamed: "redchillypowder")
    private let turmericPowderNode = SKSpriteNode(imageNamed: "turmericpowder")
    private let oilNode = SKSpriteNode(imageNamed: "oil")
    private let rawOilNode = SKSpriteNode(imageNamed: "raw-oil")
    private let rawWaterNode = SKSpriteNode(imageNamed: "raw-water")
    private let waterNode = SKSpriteNode(imageNamed: "water-mug")
    private let spoonNode = SKSpriteNode(imageNamed: "fryspoon-horizontal")
    private let sourcePointerNode = SKSpriteNode(imageNamed: "point-down")
    private let targetPointerNode = SKSpriteNode(imageNamed: "point-up")
    private let vinegarPowderNode = SKSpriteNode(imageNamed: "vinegarPowder")
    private let sugarCrystalsNode = SKSpriteNode(imageNamed: "Sugar-crystals")
    private let bowlNode = SKSpriteNode(imageNamed: "bowl")
    private let onionPlateNode = SKSpriteNode(imageNamed: "plate")
    private let tomatoPlateNode = SKSpriteNode(imageNamed: "plate")
    private let garlicPlateNode = SKSpriteNode(imageNamed: "plate")
    private let chickenPlateNode = SKSpriteNode(imageNamed: "plate")
    private let onionNode = SKSpriteNode(imageNamed: "chopped-onion")
    private let tomatoNode = SKSpriteNode(imageNamed: "chopped-tomato")
    private let garlicNode = SKSpriteNode(imageNamed: "garlic-chopped")
    private let chickenNode = SKSpriteNode(imageNamed: "chopped-rawchicken")

    private var activeDraggable: SKSpriteNode?
    private var activeHomePosition: CGPoint = .zero
    private var activeHomeParent: SKNode?
    private var activeOriginalZ: CGFloat = 0
    private var isWokPointerActiveForCurrentStep = false
    private var isOilDroppingPreviewActive = false
    private var isWaterDroppingPreviewActive = false
    private var isOilAddedToWok = false
    private var isWaterAddedToWok = false
    private var touchOffset: CGPoint = .zero
    private var originalSpoonSize: CGSize = .zero
    private var spoonShelfPosition: CGPoint = .zero
    private var oilShelfPosition: CGPoint = .zero
    private var waterShelfPosition: CGPoint = .zero
    private var spiceBoxShelfPosition: CGPoint = .zero
    private var onionPlateHomePosition: CGPoint = .zero
    private var tomatoPlateHomePosition: CGPoint = .zero
    private var garlicPlateHomePosition: CGPoint = .zero
    private var chickenPlateHomePosition: CGPoint = .zero
    
    private var isSceneInitialized = false
    private var ingredientsInWokIdentifiers = Set<String>()

    private var steps: [CookingStep] = []
    private var currentStepIndex = 0
    
    // Frying mechanics
    private var fryingTimer: TimeInterval = 0
    private var isFoodFried = false
    private var isFoodFriedStep2 = false
    private var isFoodFriedStep3 = false
    private var isPaneerMeshed = false
    private var isSyrupBoiling = false
    private var lastUpdateTime: TimeInterval = 0
    
    private var friedOnionsNode: SKSpriteNode?
    private var paneerNode: SKSpriteNode?
    
    private var ingredientsInWok: [SKSpriteNode] {
        [clovesNode, bayLeavesNode, onionNode, garlicNode]
    }
    
    private var ingredientsInWokStep2: [SKSpriteNode] {
        [tomatoNode, saltNode, turmericPowderNode, corianderPowderNode, redChillyPowderNode]
    }

    // Done callback
    var onCookingComplete: (() -> Void)?

    func resetScene() {
        // Reset
        currentStepIndex = 0
        fryingTimer = 0
        isFoodFried = false
        isFoodFriedStep2 = false
        isFoodFriedStep3 = false
        isPaneerMeshed = false
        isSyrupBoiling = false
        isOilAddedToWok = false
        isWaterAddedToWok = false
        ingredientsInWokIdentifiers.removeAll()
        lastUpdateTime = 0
        activeDraggable = nil
        isWokPointerActiveForCurrentStep = false
        isOilDroppingPreviewActive = false
        isWaterDroppingPreviewActive = false
        
        
        friedOnionsNode?.removeFromParent()
        friedOnionsNode = nil
        paneerNode?.removeFromParent()
        paneerNode = nil
        
      
        cookingSurface.texture = SKTexture(imageNamed: "wokWithInduction")
        rawOilNode.alpha = 0
        rawWaterNode.alpha = 0
        
        // 4. Restore and Reset all original nodes
        let allMainNodes = [spiceBoxNode, oilNode, waterNode, spoonNode, cookingSurface, rawOilNode, rawWaterNode]
        for node in allMainNodes {
            if node.parent == nil {
                addChild(node)
            }
            node.alpha = (node === rawOilNode || node === rawWaterNode) ? 0 : 1
            node.colorBlendFactor = 0
            node.zRotation = 0
            node.setScale(1.0)
            node.removeAllActions()
        }

        // Spices
        let spiceNodes: [SKSpriteNode]
        if stateID == "WB" {
            spiceNodes = [vinegarPowderNode, sugarCrystalsNode]
        } else {
            spiceNodes = [corianderPowderNode, bayLeavesNode, clovesNode, saltNode, redChillyPowderNode, turmericPowderNode]
        }
        
        for node in spiceNodes {
            if node.parent == nil {
                spiceBoxNode.addChild(node)
            } else if node.parent !== spiceBoxNode {
                node.removeFromParent()
                spiceBoxNode.addChild(node)
            }
            node.alpha = 1
            node.colorBlendFactor = 0
            node.zRotation = 0
            node.setScale(1.0)
            node.removeAllActions()
        }
        
        // Clear
        if stateID == "PB" {
            let plates = [onionPlateNode, tomatoPlateNode, garlicPlateNode, chickenPlateNode]
            let ingredients = [onionNode, tomatoNode, garlicNode, chickenNode]
            
            for plate in plates {
                if plate.parent == nil { addChild(plate) }
                plate.alpha = 1
                plate.removeAllActions()
            }
            
            for ingredient in ingredients {
                if ingredient.parent == nil { addChild(ingredient) }
                ingredient.alpha = 1
                ingredient.colorBlendFactor = 0
                ingredient.zRotation = 0
                ingredient.setScale(1.0)
                ingredient.removeAllActions()
            }
        } else if stateID == "WB" {
            if bowlNode.parent == nil { addChild(bowlNode) }
            if garlicPlateNode.parent == nil { addChild(garlicPlateNode) }
            bowlNode.alpha = 1
            garlicPlateNode.alpha = 1
            bowlNode.removeAllActions()
            garlicPlateNode.removeAllActions()
        }
        
        // Layout
        layoutNodes()
        showCurrentStep()
    }

    init(size: CGSize, dishName: String, stateID: String) {
        self.dishName = dishName
        self.stateID = stateID
        super.init(size: size)
        
        if stateID == "PB" {
            self.steps = [
                CookingStep(instruction: "Step 1: Add oil to the wok", ingredientIdentifier: "oil", checklist: ["Oil"]),
                CookingStep(instruction: "Step 2: Add cloves to the wok", ingredientIdentifier: "cloves", checklist: ["Cloves"]),
                CookingStep(instruction: "Step 3: Add bay leaves to the wok", ingredientIdentifier: "bayLeaves", checklist: ["Bay Leaves"]),
                CookingStep(instruction: "Step 4: Add chopped onions to the wok", ingredientIdentifier: "onion", checklist: ["Onions"]),
                CookingStep(instruction: "Step 5: Add chopped garlic to the wok", ingredientIdentifier: "garlic", checklist: ["Garlic"]),
                CookingStep(instruction: "Step 6: Fry for a few minutes", ingredientIdentifier: "fry", checklist: ["Stir gently"]),
                CookingStep(instruction: "Step 7: Add chopped tomatoes to the wok", ingredientIdentifier: "tomato", checklist: ["Tomatoes"]),
                CookingStep(instruction: "Step 8: Add salt to the wok", ingredientIdentifier: "salt", checklist: ["Salt"]),
                CookingStep(instruction: "Step 9: Add turmeric powder to the wok", ingredientIdentifier: "turmeric", checklist: ["Turmeric"]),
                CookingStep(instruction: "Step 10: Add coriander powder to the wok", ingredientIdentifier: "coriander", checklist: ["Coriander"]),
                CookingStep(instruction: "Step 11: Add red chilly powder to the wok", ingredientIdentifier: "redChilly", checklist: ["Red Chilli"]),
                CookingStep(instruction: "Step 12: Fry for a few minutes", ingredientIdentifier: "fry2", checklist: ["Stir until fragrant"]),
                CookingStep(instruction: "Step 13: Add water to the wok", ingredientIdentifier: "water", checklist: ["Water"]),
                CookingStep(instruction: "Step 14: Add chopped chicken to the wok", ingredientIdentifier: "chicken", checklist: ["Chicken"]),
                CookingStep(instruction: "Step 15: Fry until cooked", ingredientIdentifier: "fry3", checklist: ["Cook until tender", "Golden brown"])
            ]
        } else if stateID == "WB" {
             self.steps = [
                 CookingStep(instruction: "Step 1: Add milk to the wok", ingredientIdentifier: "oil", checklist: ["Milk"]),
                 CookingStep(instruction: "Add vinegar powder into the wok to make a paneer", ingredientIdentifier: "vinegar", checklist: ["Vinegar powder"]),
                 CookingStep(instruction: "Use the fry spoon and stir the milk to make it a paneer", ingredientIdentifier: "fry", checklist: ["Stir until it curdles"]),
                 CookingStep(instruction: "Place the paneer on the plate to drain", ingredientIdentifier: "paneer", checklist: ["Transfer paneer"]),
                 CookingStep(instruction: "Mesh the paneer using the fry spoon until smooth", ingredientIdentifier: "meshPaneer", checklist: ["Mesh thoroughly"]),
                 CookingStep(instruction: "Tap on the meshed paneer to make it's balls", ingredientIdentifier: "paneer", checklist: ["Make balls"], interactionType: .tap),
                 CookingStep(instruction: "Add water to the wok to prepare sugar syrup", ingredientIdentifier: "water", checklist: ["Water"]),
                 CookingStep(instruction: "Add sugar crystals to the wok", ingredientIdentifier: "sugarCrystals", checklist: ["Sugar"]),
                 CookingStep(instruction: "Stir the sugar syrup using the fry spoon", ingredientIdentifier: "boilSyrup", checklist: ["Stir to dissolve"]),
                 CookingStep(instruction: "Add paneer balls to the boiling syrup", ingredientIdentifier: "addBallsToSyrup", checklist: ["Cook Rasgullas"])
             ]
         }
        
        scaleMode = .resizeFill
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.95, green: 0.94, blue: 0.91, alpha: 1)
        setupNodesIfNeeded()
        layoutNodes()
        showCurrentStep()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        layoutNodes()
    }
    
    override func update(_ currentTime: TimeInterval) {
        // Calculate delta time
        let dt = lastUpdateTime > 0 ? currentTime - lastUpdateTime : 0
        lastUpdateTime = currentTime
        
        guard currentStepIndex < steps.count else { return }
        let currentStepID = steps[currentStepIndex].ingredientIdentifier
        
        // 1. FIRST FRY STEP
        if currentStepID == "fry" {
            // If already fried, no need to update visuals further
            if isFoodFried { return }
            
            // Check if spoon is active and being dragged over the wok
            if let activeDraggable, activeDraggable === spoonNode {
                // Check if spoon center is within wok bounds (with some margin)
                let wokFrame = cookingSurface.frame.insetBy(dx: -20, dy: -20)
                if wokFrame.contains(activeDraggable.position) {
                    // User is "frying"
                    fryingTimer += dt
                    
                    // Visual feedback: tint ingredients gradually
                    let progress = min(CGFloat(fryingTimer) / 3.0, 1.0) // 3 seconds to full fry
                    let goldenColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
                    
                    for ingredient in ingredientsInWok {
                        // Only affect ingredients that are actually in the scene (wok)
                        if ingredient.parent != nil && ingredient.alpha > 0 {
                            ingredient.color = goldenColor
                            ingredient.colorBlendFactor = progress * 0.8
                        }
                    }
                    
                    // Pulse wok slightly to show heat/activity
                    if cookingSurface.action(forKey: "heatPulse") == nil {
                        let currentScale = cookingSurface.xScale
                        let pulse = SKAction.sequence([
                            .scale(to: currentScale * 1.01, duration: 0.2),
                            .scale(to: currentScale, duration: 0.2)
                        ])
                        cookingSurface.run(pulse, withKey: "heatPulse")
                    }
                    
                    // If fried enough, transform
                    if fryingTimer >= 3.0 {
                        if stateID == "PB" {
                            transformIngredientsToFriedOnions()
                        } else if stateID == "WB" {
                            transformMilkToPaneer()
                        }
                        isFoodFried = true
                        finishInteractiveFrying()
                    }
                }
            }
        }
        // 2. SECOND FRY STEP (Tomato + Spices)
        else if currentStepID == "fry2" {
            // If already fried step 2, return
            if isFoodFriedStep2 { return }
            
            // Check if spoon is active and being dragged over the wok
            if let activeDraggable, activeDraggable === spoonNode {
                let wokFrame = cookingSurface.frame.insetBy(dx: -20, dy: -20)
                if wokFrame.contains(activeDraggable.position) {
                    fryingTimer += dt
                    
                    // Visual feedback: darken/cook the new ingredients (tomatoes, spices)
                    let progress = min(CGFloat(fryingTimer) / 3.0, 1.0)
                    // Darker/Redder tint for cooking tomatoes/spices
                    let cookedColor = SKColor(red: 0.8, green: 0.4, blue: 0.0, alpha: 1.0)
                    
                    for ingredient in ingredientsInWokStep2 {
                        if ingredient.parent != nil && ingredient.alpha > 0 {
                            ingredient.color = cookedColor
                            ingredient.colorBlendFactor = progress * 0.6
                        }
                    }
                    
                    // Also darken the fried onions a bit more
                    if let friedOnions = friedOnionsNode {
                         friedOnions.color = SKColor(red: 0.6, green: 0.3, blue: 0.0, alpha: 1.0)
                         friedOnions.colorBlendFactor = progress * 0.4
                    }
                    
                    // Pulse wok
                    if cookingSurface.action(forKey: "heatPulse") == nil {
                        let currentScale = cookingSurface.xScale
                        let pulse = SKAction.sequence([
                            .scale(to: currentScale * 1.01, duration: 0.2),
                            .scale(to: currentScale, duration: 0.2)
                        ])
                        cookingSurface.run(pulse, withKey: "heatPulse")
                    }
                    
                    // Completion
                    if fryingTimer >= 3.0 {
                        transformStep2IngredientsToFriedOnions()
                        isFoodFriedStep2 = true
                        finishInteractiveFrying()
                    }
                }
            }
        }
    // 3. THIRD FRY STEP (Chicken)
        else if currentStepID == "fry3" {
            if isFoodFriedStep3 { return }
            if let activeDraggable, activeDraggable === spoonNode {
                let wokFrame = cookingSurface.frame.insetBy(dx: -20, dy: -20)
                if wokFrame.contains(activeDraggable.position) {
                    fryingTimer += dt
                    let progress = min(CGFloat(fryingTimer) / 3.0, 1.0)
                    
                    // Visual feedback: cook the chicken
                    if chickenNode.parent != nil {
                        // Blend towards a cooked color
                        let cookedColor = SKColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0)
                        chickenNode.color = cookedColor
                        chickenNode.colorBlendFactor = progress * 0.5
                    }
                    
                    if fryingTimer >= 3.0 {
                        transformToFinalCurry()
                        isFoodFriedStep3 = true
                        finishInteractiveFrying()
                    }
                    
                    if cookingSurface.action(forKey: "heatPulse") == nil {
                         let currentScale = cookingSurface.xScale
                         let pulse = SKAction.sequence([
                             .scale(to: currentScale * 1.01, duration: 0.2),
                             .scale(to: currentScale, duration: 0.2)
                         ])
                         cookingSurface.run(pulse, withKey: "heatPulse")
                     }
                }
            }
        }
        // 4. MESH PANEER STEP (WB)
        else if currentStepID == "meshPaneer" {
            if isPaneerMeshed { return }
            if let activeDraggable, activeDraggable === spoonNode {
                let plateFrame = garlicPlateNode.frame.insetBy(dx: -20, dy: -20)
                if plateFrame.contains(activeDraggable.position) {
                    fryingTimer += dt
                    
                    // Visual feedback: scale the paneer slightly to show it's being worked on
                    if let paneer = paneerNode {
                        let scale = 1.0 + sin(CGFloat(fryingTimer) * 10) * 0.05
                        paneer.setScale(scale)
                    }
                    
                    if fryingTimer >= 1.0 {
                        transformPaneerToMeshed()
                        isPaneerMeshed = true
                        finishInteractiveFrying()
                    }
                }
            }
        }
        // 5. BOIL SYRUP STEP (WB)
        else if currentStepID == "boilSyrup" {
            if isSyrupBoiling { return }
            if let activeDraggable, activeDraggable === spoonNode {
                let wokFrame = cookingSurface.frame.insetBy(dx: -20, dy: -20)
                if wokFrame.contains(activeDraggable.position) {
                    fryingTimer += dt
                    
                    if fryingTimer >= 3.0 {
                        transformToBoilingSyrup()
                        isSyrupBoiling = true
                        finishInteractiveFrying()
                    }
                    
                    if cookingSurface.action(forKey: "heatPulse") == nil {
                         let currentScale = cookingSurface.xScale
                         let pulse = SKAction.sequence([
                             .scale(to: currentScale * 1.01, duration: 0.2),
                             .scale(to: currentScale, duration: 0.2)
                         ])
                         cookingSurface.run(pulse, withKey: "heatPulse")
                     }
                }
            }
        }
    }
    
    private func transformIngredientsToFriedOnions() {
        // function handles the final swap to the fried-onions image
        
        // 1. Fade out raw ingredients
        for ingredient in ingredientsInWok {
            if ingredient.parent != nil {
                ingredient.run(.sequence([
                    .fadeOut(withDuration: 0.3),
                    .removeFromParent()
                ]))
            }
        }
        
        // 2. Show fried onions image
        let friedOnions = SKSpriteNode(imageNamed: "fried-onions")
        // Position exactly where raw oil was
        let oilCenterY = self.cookingSurface.position.y + (self.cookingSurface.size.height * 0.08)
        friedOnions.position = CGPoint(x: self.cookingSurface.position.x, y: oilCenterY)
        friedOnions.zPosition = 6
        friedOnions.alpha = 0
        
        // Scale appropriately (28% of wok width as decided)
        let targetWidth = self.cookingSurface.size.width * 0.28
        let scale = targetWidth / friedOnions.size.width
        friedOnions.setScale(scale)
        
        self.addChild(friedOnions)
        self.friedOnionsNode = friedOnions
        
        // Fade in
        friedOnions.run(.fadeIn(withDuration: 0.3))
    }

    private func transformMilkToPaneer() {
        // 1. Hide the milk (which is rawOilNode in WB)
        rawOilNode.run(.fadeOut(withDuration: 0.3))
        
        // 2. Hide vinegar powder if it was added as a child of scene
        vinegarPowderNode.run(.fadeOut(withDuration: 0.3))
        
        // 3. Show sieved paneer in the wok
        let paneer = SKSpriteNode(imageNamed: "paneer-sieved")
        // Use same center logic as oil/milk
        let oilCenterY = self.cookingSurface.position.y + (self.cookingSurface.size.height * 0.08)
        paneer.position = CGPoint(x: self.cookingSurface.position.x, y: oilCenterY)
        
        // Size it similar to milk
        paneer.size = rawOilNode.size
        paneer.zPosition = 6
        paneer.alpha = 0
        addChild(paneer)
        paneerNode = paneer
        
        paneer.run(.fadeIn(withDuration: 0.5))
        
        // Pulse wok to show completion
        cookingSurface.run(.sequence([
            .scale(to: cookingSurface.xScale * 1.05, duration: 0.2),
            .scale(to: cookingSurface.xScale, duration: 0.2)
        ]))
    }

    private func transformPaneerToMeshed() {
        guard let oldPaneer = paneerNode else { return }
        
        // 1. Hide the old paneer
        oldPaneer.run(.sequence([
            .fadeOut(withDuration: 0.3),
            .removeFromParent()
        ]))
        
        // 2. Show meshed paneer on the plate
        let meshedPaneer = SKSpriteNode(imageNamed: "paneer-meshed")
        meshedPaneer.position = oldPaneer.position
        meshedPaneer.size = oldPaneer.size
        meshedPaneer.zPosition = 7
        meshedPaneer.alpha = 0
        addChild(meshedPaneer)
        paneerNode = meshedPaneer
        
        meshedPaneer.run(.fadeIn(withDuration: 0.5))
        
        // Pulse plate to show transformation
        garlicPlateNode.run(.sequence([
            .scale(to: garlicPlateNode.xScale * 1.05, duration: 0.2),
            .scale(to: garlicPlateNode.xScale, duration: 0.2)
        ]))
    }

    private func handleTap(on node: SKSpriteNode, step: CookingStep) {
        if step.ingredientIdentifier == "paneer" && step.interactionType == .tap {
            transformToPaneerBalls()
            
            showSuccessMessage(text: "Perfectly formed balls!")
            
            // Mark complete visually
            viewModel?.markAllItemsCompleted()
            
            // Advance step
            let wait = SKAction.wait(forDuration: 1.0)
            let advance = SKAction.run { [weak self] in
                guard let self = self else { return }
                self.currentStepIndex += 1
                self.showCurrentStep()
            }
            self.run(.sequence([wait, advance]))
        }
    }

    private func transformToPaneerBalls() {
        guard let meshedPaneer = paneerNode else { return }
        
        // Threshold paneer
        meshedPaneer.run(.sequence([
            .fadeOut(withDuration: 0.3),
            .removeFromParent()
        ]))
        
        // Show balls
        let balls = SKSpriteNode(imageNamed: "paneer-balls")
        balls.position = meshedPaneer.position
        // Increase the size of the balls by 20% compared to the meshed paneer
        balls.size = CGSize(width: meshedPaneer.size.width * 1.2, height: meshedPaneer.size.height * 1.2)
        balls.zPosition = 7
        balls.alpha = 0
        addChild(balls)
        paneerNode = balls
        
        balls.run(.fadeIn(withDuration: 0.5))
        
        // Pulse plate
        garlicPlateNode.run(.sequence([
            .scale(to: garlicPlateNode.xScale * 1.1, duration: 0.15),
            .scale(to: garlicPlateNode.xScale, duration: 0.15)
        ]))
    }
    
    private func transformStep2IngredientsToFriedOnions() {
        // 1. Fade out Step 2 ingredients (tomatoes, spices)
        for ingredient in ingredientsInWokStep2 {
            if ingredient.parent != nil {
                ingredient.run(.sequence([
                    .fadeOut(withDuration: 0.3),
                    .removeFromParent()
                ]))
            }
        }
        
        // 2. Ensure fried onions (masala base) is prominent and cooked
        if let friedOnions = friedOnionsNode {
            // Ensure it's fully visible
            friedOnions.alpha = 1.0
            // Apply a rich cooked color (darker golden/brown) to represent the full masala
            let cookedMasalaColor = SKColor(red: 0.7, green: 0.35, blue: 0.0, alpha: 1.0)
            friedOnions.run(.colorize(with: cookedMasalaColor, colorBlendFactor: 0.6, duration: 0.3))
            
            // Maybe pulse it once to show "transformation"
            friedOnions.run(.sequence([
                .scale(to: friedOnions.xScale * 1.1, duration: 0.15),
                .scale(to: friedOnions.xScale, duration: 0.15)
            ]))
        } else {
            // Fallback: if for some reason it's missing, re-create it (unlikely but safe)
            transformIngredientsToFriedOnions()
            // And then tint it
            friedOnionsNode?.color = SKColor(red: 0.7, green: 0.35, blue: 0.0, alpha: 1.0)
            friedOnionsNode?.colorBlendFactor = 0.6
        }
    }

    private func transformToFinalCurry() {
        // Fade out chicken node and replace wok texture with Final-chickencurry
        chickenNode.run(.sequence([
            .fadeOut(withDuration: 0.5),
            .removeFromParent()
        ]))
        
        // Ensure separate onions are gone (should already be hidden)
        friedOnionsNode?.removeFromParent()
        
        // Remove raw oil as well so it doesn't overlay the final curry
        rawOilNode.run(.sequence([
            .fadeOut(withDuration: 0.5),
            .removeFromParent()
        ]))
        
        // Animate the wok texture change
        let pulse = SKAction.sequence([
            .scale(to: cookingSurface.xScale * 1.1, duration: 0.2),
            .run { [weak self] in
                self?.cookingSurface.texture = SKTexture(imageNamed: "Final-chickencurry")
            },
            .scale(to: cookingSurface.xScale, duration: 0.2),
            .wait(forDuration: 1.0),
            .run { [weak self] in
                self?.onCookingComplete?()
            }
        ])
        cookingSurface.run(pulse)
    }

    private func transformToFinalRasgulla() {
        // Animate the wok texture change to Rasgulla-final
        let pulse = SKAction.sequence([
            .scale(to: cookingSurface.xScale * 1.1, duration: 0.2),
            .run { [weak self] in
                self?.cookingSurface.texture = SKTexture(imageNamed: "Rasgulla-final")
            },
            .scale(to: cookingSurface.xScale, duration: 0.2),
            .wait(forDuration: 1.0),
            .run { [weak self] in
                self?.onCookingComplete?()
            }
        ])
        cookingSurface.run(pulse)
    }

    private func transformToBoilingSyrup() {
        // Hide sugar crystals if they were added as a child of scene
        sugarCrystalsNode.run(.fadeOut(withDuration: 0.3))
        
        // Hide any previous liquid (like raw-milk/raw-oil/raw-water)
        rawOilNode.run(.fadeOut(withDuration: 0.3))
        rawWaterNode.run(.fadeOut(withDuration: 0.3))
        
        // Change the wok texture to boiling sugar water
        let pulse = SKAction.sequence([
            .scale(to: cookingSurface.xScale * 1.05, duration: 0.2),
            .run { [weak self] in
                self?.cookingSurface.texture = SKTexture(imageNamed: "wokInuction-boilingsugarwater")
            },
            .scale(to: cookingSurface.xScale, duration: 0.2)
        ])
        cookingSurface.run(pulse)
    }

    // MARK: - Auto-Return Logic
    private func finishInteractiveFrying() {
        // Mark items as completed visually
        viewModel?.markAllItemsCompleted()
        
        // Reset timer
        fryingTimer = 0
        
        // Disable drag interaction immediately
        activeDraggable = nil
        
        // Animate spoon back home
        spoonNode.removeAllActions()
        
        // Ensure texture is horizontal
        spoonNode.texture = SKTexture(imageNamed: "fryspoon-horizontal")
        spoonNode.size = originalSpoonSize
        
        let moveAction = SKAction.move(to: spoonShelfPosition, duration: 0.3)
        moveAction.timingMode = .easeOut
        
        spoonNode.run(moveAction) { [weak self] in
            guard let self = self else { return }
            self.restoreNodeToHome(self.spoonNode)
            
            // Advance step
            self.currentStepIndex += 1
            self.showCurrentStep()
            self.hideWokPointer()
        }
    }
    
    private func restoreNodeToHome(_ node: SKSpriteNode) {
        if node === spoonNode {
             // Special handling for spoon: always return to shelf
             node.removeFromParent()
             addChild(node) // Spoon is usually child of scene
             node.position = spoonShelfPosition
             node.zPosition = activeOriginalZ
             return
        }
        
        // Reset logic
        // This avoids race conditions if a new drag starts before a previous one's wait-animation finishes.
        if node === oilNode {
            node.removeFromParent()
            addChild(node)
            node.position = oilShelfPosition
            node.zPosition = activeOriginalZ
            return
        }
        
        if node === waterNode {
            node.removeFromParent()
            addChild(node)
            node.position = waterShelfPosition
            node.zPosition = activeOriginalZ
            return
        }
        
        if let homeParent = activeHomeParent {
            node.removeFromParent()
            homeParent.addChild(node)
            
            // Re-convert scene home pos to parent space
            let localPos = homeParent.convert(self.activeHomePosition, from: self)
            node.position = localPos
            node.zPosition = self.activeOriginalZ
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard
            let touch = touches.first,
            currentStepIndex < steps.count
        else { return }
        
        let step = steps[currentStepIndex]
        guard let stepNode = nodeForStep(step) else { return }

        let location = touch.location(in: self)
        
        // Check strict hit first
        let touchedNode = atPoint(location)
        var isTargetHit = isNode(touchedNode, target: stepNode)
        
        // Hit slop
        if !isTargetHit, let parent = stepNode.parent {
            let locationInParent = parent.convert(location, from: self)
            // Use negative inset to expand the frame
            let expandedFrame = stepNode.frame.insetBy(dx: -40, dy: -40)
            if expandedFrame.contains(locationInParent) {
                isTargetHit = true
            }
        }
        
        guard isTargetHit else { return }

        // If it's a tap step, handle it immediately
        if step.interactionType == .tap {
            handleTap(on: stepNode, step: step)
            return
        }

        let draggedNode = stepNode

        activeDraggable = draggedNode
        activeHomeParent = draggedNode.parent
        activeHomePosition = draggedNode.parent?.convert(draggedNode.position, to: self) ?? draggedNode.position
        activeOriginalZ = draggedNode.zPosition
        
        // Vertical
        if draggedNode === spoonNode {
            draggedNode.texture = SKTexture(imageNamed: "fryspoon-vertical")
            let tex = draggedNode.texture!
            let ratio = tex.size().height / tex.size().width
            // Use original height as the new width base
            let newWidth = originalSpoonSize.height
            draggedNode.size = CGSize(width: newWidth, height: newWidth * ratio)
        }

        if draggedNode.parent !== self {
            let scenePosition = draggedNode.parent?.convert(draggedNode.position, to: self) ?? draggedNode.position
            draggedNode.removeFromParent()
            addChild(draggedNode)
            draggedNode.position = scenePosition
        }

        draggedNode.zPosition = 30
        
        touchOffset = CGPoint(
            x: location.x - draggedNode.position.x,
            y: location.y - draggedNode.position.y
        )
        
        showWokPointerForCurrentStep()
        updateStepPointers()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let activeDraggable else { return }
        let location = touch.location(in: self)

        activeDraggable.position = CGPoint(
            x: location.x - touchOffset.x,
            y: location.y - touchOffset.y
        )
        
        // Handle spoon constraints (if any) or other logic
        // We removed texture toggling as per request: always vertical during drag.

        
        updateOilDragPreviewIfNeeded()
        updateWaterDragPreviewIfNeeded()
        updateStepPointers()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        finishDragInteraction()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        finishDragInteraction()
    }

    private func setupNodesIfNeeded() {
        if isSceneInitialized { return }

        if stateID == "WB" {
            oilNode.texture = SKTexture(imageNamed: "Milk")
            rawOilNode.texture = SKTexture(imageNamed: "raw-milk")
            
            bowlNode.zPosition = 6
            addChild(bowlNode)
        }

        if stateID == "PB" || stateID == "WB" {
            backgroundNode.zPosition = -100
            if backgroundNode.parent == nil {
                addChild(backgroundNode)
            }
        }
        
        if cookingSurface.parent == nil {
            cookingSurface.zPosition = 5
            addChild(cookingSurface)
        }
        rawOilNode.zPosition = 6
        rawOilNode.alpha = 0
        addChild(rawOilNode)
        
        rawWaterNode.zPosition = 5.5
        rawWaterNode.alpha = 0
        addChild(rawWaterNode)

        spiceBoxNode.zPosition = 6
        oilNode.zPosition = 6
        waterNode.zPosition = 6
        spoonNode.zPosition = 6
        addChild(spiceBoxNode)
        addChild(oilNode)
        addChild(waterNode)
        addChild(spoonNode)

        let spiceNodes: [SKSpriteNode]
        if stateID == "WB" {
            spiceNodes = [vinegarPowderNode, sugarCrystalsNode]
        } else {
            spiceNodes = [
                corianderPowderNode,
                bayLeavesNode,
                clovesNode,
                saltNode,
                redChillyPowderNode,
                turmericPowderNode
            ]
        }
        
        for spiceNode in spiceNodes {
            spiceNode.zPosition = 1
            spiceBoxNode.addChild(spiceNode)
        }

        if stateID == "PB" || stateID == "WB" {
            garlicPlateNode.zPosition = 6
            addChild(garlicPlateNode)

            if stateID == "PB" {
                onionPlateNode.zPosition = 6
                tomatoPlateNode.zPosition = 6
                chickenPlateNode.zPosition = 6
                onionNode.zPosition = 7
                tomatoNode.zPosition = 7
                garlicNode.zPosition = 7
                chickenNode.zPosition = 7
                
                addChild(onionPlateNode)
                addChild(tomatoPlateNode)
                addChild(chickenPlateNode)
                addChild(onionNode)
                addChild(tomatoNode)
                addChild(garlicNode)
                addChild(chickenNode)
            }
        }

        sourcePointerNode.zPosition = 50
        targetPointerNode.zPosition = 50
        sourcePointerNode.alpha = 0
        targetPointerNode.alpha = 0
        
        addChild(sourcePointerNode)
        addChild(targetPointerNode)
        targetPointerNode.isHidden = true
        
        isSceneInitialized = true
    }

    private func layoutNodes() {
        let sceneFrame = frame
        
        // Check
        guard sceneFrame.width > 0 && sceneFrame.height > 0 else { return }

        if backgroundNode.parent != nil {
            backgroundNode.position = CGPoint(x: sceneFrame.midX, y: sceneFrame.midY)
            backgroundNode.size = sceneFrame.size
            backgroundNode.xScale = 1
            backgroundNode.yScale = 1
        }

        layoutCookingSurface(in: sceneFrame)
        layoutUtilityNodes(in: sceneFrame)
        layoutIngredientPlates(in: sceneFrame)
        updateStepPointers()
    }

    private func layoutCookingSurface(in sceneFrame: CGRect) {
        // Texture
        let textureSize = cookingSurface.texture?.size() ?? CGSize(width: 1, height: 1)
        let aspectRatio = textureSize.width / textureSize.height

        let targetWidth = sceneFrame.width * 0.28
        let targetHeight = min(targetWidth / aspectRatio, sceneFrame.height * 0.18)
        let targetFinalWidth = targetHeight * aspectRatio

        cookingSurface.size = CGSize(width: targetFinalWidth * 2.0, height: targetHeight * 2.0)
        cookingSurface.position = CGPoint(x: sceneFrame.midX, y: sceneFrame.maxY * 0.26)
        layoutRawOilInWok()
    }

    private func layoutUtilityNodes(in sceneFrame: CGRect) {
        // Shelf
        updateShelfNodesPositions(in: sceneFrame)

        let spiceTexture = spiceBoxNode.texture?.size() ?? CGSize(width: 1, height: 1)
        
        // Scaling
        let oilTextureName = stateID == "WB" ? "Milk" : "oil"
        let waterTextureName = "water-mug"
        let spoonTextureName = "fryspoon-horizontal"
        
        let oilTexture = SKTexture(imageNamed: oilTextureName).size()
        let waterTexture = SKTexture(imageNamed: waterTextureName).size()
        let spoonTexture = SKTexture(imageNamed: spoonTextureName).size()

        let spiceWidth = sceneFrame.width * 0.26
        let oilWidth = sceneFrame.width * 0.17
        let waterWidth = sceneFrame.width * 0.10
        let spoonWidth = sceneFrame.width * 0.17

        spiceBoxNode.size = CGSize(width: spiceWidth, height: spiceWidth * (spiceTexture.height / spiceTexture.width))
        spiceBoxNode.position = spiceBoxShelfPosition
        
        // Place the oil bottle
        if oilNode.parent != nil && activeDraggable !== oilNode {
            oilNode.texture = SKTexture(imageNamed: oilTextureName)
            oilNode.size = CGSize(width: oilWidth, height: oilWidth * (oilTexture.height / oilTexture.width))
            oilNode.position = oilShelfPosition
            isOilDroppingPreviewActive = false
        } else if activeDraggable === oilNode {
            activeHomePosition = oilShelfPosition // Update home position for current drag
        }
        
        // Place the water mug
        if waterNode.parent != nil && activeDraggable !== waterNode {
            waterNode.texture = SKTexture(imageNamed: waterTextureName)
            waterNode.size = CGSize(width: waterWidth, height: waterWidth * (waterTexture.height / waterTexture.width))
            waterNode.position = waterShelfPosition
            isWaterDroppingPreviewActive = false
        } else if activeDraggable === waterNode {
            activeHomePosition = waterShelfPosition // Update home position for current drag
        }
        
        // Place the spoon
        if spoonNode.parent != nil && activeDraggable !== spoonNode {
            spoonNode.texture = SKTexture(imageNamed: spoonTextureName)
            spoonNode.size = CGSize(width: spoonWidth, height: spoonWidth * (spoonTexture.height / spoonTexture.width))
            spoonNode.position = spoonShelfPosition
        } else if activeDraggable === spoonNode {
            activeHomePosition = spoonShelfPosition // Update home position for current drag
        }
        
        originalSpoonSize = CGSize(width: spoonWidth, height: spoonWidth * (spoonTexture.height / spoonTexture.width))

        layoutSpicesInSpiceBox()
    }

    private func updateShelfNodesPositions(in sceneFrame: CGRect) {
        let shelfY = sceneFrame.maxY * 0.53
        spiceBoxShelfPosition = CGPoint(x: sceneFrame.midX - sceneFrame.width * 0.36, y: shelfY - 75)
        spoonShelfPosition = CGPoint(x: sceneFrame.midX - sceneFrame.width * 0.01 , y: shelfY - 80)
        waterShelfPosition = CGPoint(x: sceneFrame.midX + sceneFrame.width * 0.2, y: shelfY - 40)
        oilShelfPosition = CGPoint(x: sceneFrame.midX + sceneFrame.width * 0.34, y: shelfY - 40)
    }

    private func layoutIngredientPlates(in sceneFrame: CGRect) {
        let plateTexture = onionPlateNode.texture?.size() ?? CGSize(width: 1, height: 1)
        let plateWidth = sceneFrame.width * 0.15
        let plateHeight = plateWidth * (plateTexture.height / plateTexture.width)

        onionPlateNode.size = CGSize(width: plateWidth, height: plateHeight)
        tomatoPlateNode.size = CGSize(width: plateWidth, height: plateHeight)
        garlicPlateNode.size = CGSize(width: plateWidth, height: plateHeight)
        chickenPlateNode.size = CGSize(width: plateWidth, height: plateHeight)

        let ingredientWidth = plateWidth * 0.60
        sizeIngredient(onionNode, width: ingredientWidth)
        sizeIngredient(tomatoNode, width: ingredientWidth)
        sizeIngredient(garlicNode, width: ingredientWidth)
        sizeIngredient(chickenNode, width: ingredientWidth)

        let topRowY = sceneFrame.maxY * 0.30
        let bottomRowY = sceneFrame.maxY * 0.21
        let leftColumnX = sceneFrame.midX - sceneFrame.width * 0.28
        let rightColumnX = sceneFrame.midX + sceneFrame.width * (stateID == "WB" ? 0.32 : 0.28)

        onionPlateHomePosition = CGPoint(x: leftColumnX, y: topRowY)
        tomatoPlateHomePosition = CGPoint(x: leftColumnX, y: bottomRowY)
        garlicPlateHomePosition = CGPoint(x: rightColumnX, y: topRowY)
        chickenPlateHomePosition = CGPoint(x: rightColumnX, y: bottomRowY)
        
        onionPlateNode.position = onionPlateHomePosition
        tomatoPlateNode.position = tomatoPlateHomePosition
        garlicPlateNode.position = garlicPlateHomePosition
        chickenPlateNode.position = chickenPlateHomePosition

        if stateID == "WB" {
            // Scale up the plate for WB
            let wbPlateWidth = sceneFrame.width * 0.18
            let wbPlateHeight = wbPlateWidth * (plateTexture.height / plateTexture.width)
            garlicPlateNode.size = CGSize(width: wbPlateWidth, height: wbPlateHeight)
            
            let bowlTexture = bowlNode.texture?.size() ?? CGSize(width: 1, height: 1)
            let bowlWidth = sceneFrame.width * 0.22 // Increased from 0.18
            bowlNode.size = CGSize(width: bowlWidth, height: bowlWidth * (bowlTexture.height / bowlTexture.width))
            // Position it below the garlic plate (where paneer balls are)
            bowlNode.position = CGPoint(x: garlicPlateNode.position.x, y: garlicPlateNode.position.y - wbPlateHeight * 0.95)
        }

        // Only update positions of ingredients if they are NOT in the wok AND NOT being dragged
        let ingredients: [(SKSpriteNode, CGPoint, String)] = [
            (onionNode, onionPlateHomePosition, "onion"),
            (tomatoNode, tomatoPlateHomePosition, "tomato"),
            (garlicNode, garlicPlateHomePosition, "garlic"),
            (chickenNode, chickenPlateHomePosition, "chicken")
        ]
        
        for (node, homePos, id) in ingredients {
            let targetPos = CGPoint(x: homePos.x, y: homePos.y + 10)
            if !ingredientsInWokIdentifiers.contains(id) && activeDraggable !== node {
                node.position = targetPos
            } else if activeDraggable === node {
                activeHomePosition = targetPos // Update home position for current drag
            }
        }
    }

    private func sizeIngredient(_ node: SKSpriteNode, width: CGFloat) {
        let texture = node.texture?.size() ?? CGSize(width: 1, height: 1)
        node.size = CGSize(width: width, height: width * (texture.height / texture.width))
    }

    private func layoutSpicesInSpiceBox() {
        let boxSize = spiceBoxNode.size
        guard boxSize.width > 0, boxSize.height > 0 else { return }

        let sectionCoordinates: [(SKSpriteNode, CGPoint, String)]
        if stateID == "WB" {
            sectionCoordinates = [
                (vinegarPowderNode, CGPoint(x: -0.01, y: 0.10), "vinegar"),
                (sugarCrystalsNode, CGPoint(x: 0.2, y: -0.03), "sugarCrystals")
            ]
        } else {
            sectionCoordinates = [
                (corianderPowderNode, CGPoint(x: -0.01, y: 0.10), "coriander"),
                (bayLeavesNode, CGPoint(x: 0.2, y: 0.18), "bayLeaves"),
                (clovesNode, CGPoint(x: -0.25, y: 0.07), "cloves"),
                (saltNode, CGPoint(x: 0.2, y: -0.03), "salt"),
                (redChillyPowderNode, CGPoint(x: 0.26, y: 0.05), "redChilly"),
                (turmericPowderNode, CGPoint(x: -0.09, y: -0.03), "turmeric")
            ]
        }

        let spiceWidth = boxSize.width * 0.16
        for (node, normalizedPoint, id) in sectionCoordinates {
            node.size = CGSize(width: spiceWidth, height: spiceWidth)
            
            let targetPos = CGPoint(
                x: normalizedPoint.x * boxSize.width,
                y: normalizedPoint.y * boxSize.height
            )
            
            // Only reposition spice if it's NOT in the wok AND NOT being dragged
            if !ingredientsInWokIdentifiers.contains(id) && activeDraggable !== node {
                node.position = targetPos
            } else if activeDraggable === node {
                // If it's being dragged, we need to convert the targetPos to scene coordinates
                // since activeHomePosition is in scene coordinates.
                // targetPos is relative to spiceBoxNode.
                let sceneTargetPos = convert(targetPos, from: spiceBoxNode)
                activeHomePosition = sceneTargetPos
            }
        }
    }

    func showCurrentStep() {
        guard currentStepIndex < steps.count else {
            viewModel?.completeCooking()
            hideStepPointers()
            return
        }

        let step = steps[currentStepIndex]
        hideWokPointer()
        viewModel?.update(instruction: step.instruction, checklist: step.checklist)
        updateStepPointers()
    }

    private func finishDragInteraction() {
        guard
            let activeDraggable,
            currentStepIndex < steps.count
        else { return }

        let step = steps[currentStepIndex]
        let isPaneerPlateStep = step.ingredientIdentifier == "paneer"
        
        let dropTarget: CGRect
        if isPaneerPlateStep {
            dropTarget = garlicPlateNode.frame.insetBy(dx: -20, dy: -20)
        } else {
            dropTarget = cookingSurface.frame.insetBy(dx: -10, dy: -10)
        }
        
        let didDropInTarget = activeDraggable.frame.intersects(dropTarget)
        let ingredientMatchesStep = activeDraggable === nodeForStep(step)

        setOilDroppingPreview(active: false)

        if step.ingredientIdentifier != "water" || !didDropInTarget || !ingredientMatchesStep {
            setWaterDroppingPreview(active: false)
        }

        if didDropInTarget && ingredientMatchesStep {
            handleCorrectDrop(activeDraggable, step: step)
        } else {
            handleIncorrectDrop(activeDraggable)
        }

        updateStepPointers()
        self.activeDraggable = nil
    }

    private func handleCorrectDrop(_ node: SKSpriteNode, step: CookingStep) {
        // Success
        let ingredientName = step.checklist.first ?? "Item"
        var successMsg = "Excellent!! \(ingredientName) added!"
        
        if step.ingredientIdentifier == "fry" || step.ingredientIdentifier == "fry2" || step.ingredientIdentifier == "fry3" {
            successMsg = "Perfectly stirred!"
        } else if step.ingredientIdentifier == "meshPaneer" {
            successMsg = "Perfectly meshed!"
        } else if step.ingredientIdentifier == "boilSyrup" {
            successMsg = "Perfectly boiled!"
        } else if step.ingredientIdentifier == "paneer" {
             successMsg = "Paneer is ready to drain!"
        } else if step.ingredientIdentifier == "addBallsToSyrup" {
             successMsg = "Cooking Rasgullas!"
        }
        
        if step.ingredientIdentifier == "oil" || step.ingredientIdentifier == "water" {
            showSuccessMessage(text: successMsg)
            viewModel?.markAllItemsCompleted()
            
            let isWater = step.ingredientIdentifier == "water"
            if isWater {
                self.isWaterAddedToWok = true
                self.ingredientsInWokIdentifiers.insert("water")
            } else {
                self.isOilAddedToWok = true
                self.ingredientsInWokIdentifiers.insert("oil")
            }
            
            let wait = SKAction.wait(forDuration: 1.0)
            
            let updateWok = SKAction.run { [weak self] in
                guard let self else { return }
                if isWater {
                    if self.stateID == "PB" {
                        self.cookingSurface.texture = SKTexture(imageNamed: "waterIn-friedOnion")
                        self.friedOnionsNode?.alpha = 0
                    } else if self.stateID == "WB" {
                        self.showRawWaterInWok()
                        self.rawWaterNode.zPosition = 5.5
                    }
                    self.rawOilNode.alpha = 0
                } else {
                    self.showRawOilInWok()
                }
            }
            
            let homePos = isWater ? waterShelfPosition : oilShelfPosition
            let moveBack = SKAction.move(to: homePos, duration: 0.3)
            moveBack.timingMode = .easeInEaseOut
            
            let restore = SKAction.run { [weak self, weak node] in
                guard let self, let node else { return }
                node.texture = SKTexture(imageNamed: isWater ? (stateID == "WB" ? "water-mug" : "water-mug") : (stateID == "WB" ? "Milk" : "oil"))
                
                // Reset size for horizontal/shelf state
                if isWater {
                    let sceneWidth = self.frame.width
                    let baseWidth = sceneWidth * 0.10
                    if let texture = node.texture {
                         let ratio = texture.size().height / texture.size().width
                         node.size = CGSize(width: baseWidth, height: baseWidth * ratio)
                    }
                } else {
                    let sceneWidth = self.frame.width
                    let oilWidth = sceneWidth * 0.17
                    if let texture = node.texture {
                         let ratio = texture.size().height / texture.size().width
                         node.size = CGSize(width: oilWidth, height: oilWidth * ratio)
                    }
                }

                self.restoreNodeToHome(node)
                self.hideWokPointer()
                self.currentStepIndex += 1
                self.showCurrentStep()
            }
            
            node.run(.sequence([wait, updateWok, moveBack, restore]))
            return
        }

        if step.ingredientIdentifier == "fry" || step.ingredientIdentifier == "fry2" || step.ingredientIdentifier == "fry3" || step.ingredientIdentifier == "meshPaneer" || step.ingredientIdentifier == "boilSyrup" {
            // Keep the spoon vertical for the animation
            node.texture = SKTexture(imageNamed: "fryspoon-vertical")
            // Adjust size for vertical texture
            let newTextureSize = node.texture?.size() ?? CGSize(width: 1, height: 1)
            let currentWidth = node.size.width
            node.size = CGSize(width: currentWidth, height: currentWidth * (newTextureSize.height / newTextureSize.width))
            
            // Check if already completed interactively
            let isCompleted = (step.ingredientIdentifier == "fry" && isFoodFried) ||
                              (step.ingredientIdentifier == "fry2" && isFoodFriedStep2) ||
                              (step.ingredientIdentifier == "fry3" && isFoodFriedStep3) ||
                              (step.ingredientIdentifier == "meshPaneer" && isPaneerMeshed) ||
                              (step.ingredientIdentifier == "boilSyrup" && isSyrupBoiling)
            
            if isCompleted {
                // Sequence
                showSuccessMessage(text: successMsg)
                
                // Check off the item in the list
                self.viewModel?.markAllItemsCompleted()
                
                let complete = SKAction.run { [weak self, weak node] in
                    guard let self else { return }
                    self.hideWokPointer()
                    if let node {
                        node.alpha = 1
                        node.zRotation = 0
                        node.zPosition = self.activeOriginalZ
                        node.texture = SKTexture(imageNamed: "fryspoon-horizontal")
                        node.size = self.originalSpoonSize
                        
                        self.restoreNodeToHome(node)
                    }
                    self.currentStepIndex += 1
                    self.showCurrentStep()
                }
                
                // Delay
                let delay = SKAction.wait(forDuration: 0.8)
                node.run(.sequence([delay, complete]))
                return
            } else {
                // Not completed yet. Return the spoon home so user can try again.
                let moveBack = SKAction.move(to: activeHomePosition, duration: 0.25)
                moveBack.timingMode = .easeInEaseOut
                
                let restore = SKAction.run { [weak self, weak node] in
                    guard let self, let node else { return }
                    node.texture = SKTexture(imageNamed: "fryspoon-horizontal")
                    node.size = self.originalSpoonSize
                    self.restoreNodeToHome(node)
                }
                node.run(.sequence([moveBack, restore]))
                return
            }
        }



        if step.ingredientIdentifier == "addBallsToSyrup" {
            showSuccessMessage(text: successMsg)
            viewModel?.markAllItemsCompleted()
            
            let oilCenterY = cookingSurface.position.y + (cookingSurface.size.height * 0.08)
            let targetPosition = CGPoint(x: cookingSurface.position.x, y: oilCenterY)
            
            let moveToWok = SKAction.move(to: targetPosition, duration: 0.25)
            let scale = SKAction.scale(to: 0.5, duration: 0.25)
            let group = SKAction.group([moveToWok, scale])
            
            let complete = SKAction.run { [weak self, weak node] in
                guard let self, let node else { return }
                node.run(.fadeOut(withDuration: 0.5))
                self.transformToFinalRasgulla()
            }
            node.run(.sequence([group, complete]))
            return
        }

        // Standard ingredient drop: Move to wok, scale down slightly, but DO NOT fade out completely.
        // We want them to remain visible in the wok.
        
        let targetPosition: CGPoint
        let targetScale: CGFloat
        
        if step.ingredientIdentifier == "paneer" {
            // Drop on the garlic plate (right column, top row)
            targetPosition = garlicPlateNode.position
            targetScale = 0.65 // Slightly larger for the plate
        } else {
            // Randomize position slightly within the wok to avoid perfect stacking
            // Use the same center as the raw oil (cookingSurface.y + height*0.08)
            let oilCenterY = cookingSurface.position.y + (cookingSurface.size.height * 0.08)
            
            let randomX = CGFloat.random(in: -25...25)
            let randomY = CGFloat.random(in: -15...15)
            
            targetPosition = CGPoint(
                x: cookingSurface.position.x + randomX,
                y: oilCenterY + randomY
            )
            targetScale = 0.5
        }
        
        let moveToTarget = SKAction.move(to: targetPosition, duration: 0.25)
        moveToTarget.timingMode = .easeOut
        
        let scale = SKAction.scale(to: targetScale, duration: 0.25)
        let group = SKAction.group([scale, moveToTarget])
        
        let complete = SKAction.run { [weak self, weak node] in
            guard let self, let node else { return }
            
            // Not oil bottle
            // Show oil pool
if step.ingredientIdentifier == "paneer" {
                // Keep paneer
                node.zPosition = 7
                node.position = targetPosition
            } else {
                // For solid ingredients (cloves, bay leaves, onion, garlic), keep them in the wok.
                self.ingredientsInWokIdentifiers.insert(step.ingredientIdentifier)
                // We need to ensure they are rendered *above* the wok but *below* foreground items if any.
                // Currently cookingSurface is zPosition=5.
                node.zPosition = 6
                
                // It's already at the target position. We just leave it there.
                // However, since `node` was removed from its original parent and added to `self` (scene) during drag,
                // it is now a child of the scene at the correct position.
                // We don't remove it. We don't restore it.
            }
            
            self.showSuccessMessage(text: successMsg)
            self.viewModel?.markAllItemsCompleted()
            
            self.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.8),
                SKAction.run { [weak self] in
                    self?.hideWokPointer()
                    self?.currentStepIndex += 1
                    self?.showCurrentStep()
                }
            ]))
        }

        node.run(.sequence([group, complete]))
    }

    private func handleIncorrectDrop(_ node: SKSpriteNode) {
        let moveBack = SKAction.move(to: activeHomePosition, duration: 0.22)
        moveBack.timingMode = .easeOut
        
        let restore = SKAction.run { [weak self, weak node] in
            guard let self, let node else { return }
            node.zPosition = self.activeOriginalZ
            
            if node === self.spoonNode {
                node.texture = SKTexture(imageNamed: "fryspoon-horizontal")
                node.size = self.originalSpoonSize
            }
            
            self.restoreNodeToHome(node)
        }
        node.run(.sequence([moveBack, restore]))
    }

    private func updateStepPointers() {
        guard currentStepIndex < steps.count, let sourceNode = nodeForStep(steps[currentStepIndex]) else {
            hideStepPointers()
            return
        }

        let pointerSide = min(frame.width, frame.height) * 0.05
        sourcePointerNode.size = CGSize(width: pointerSide, height: pointerSide)
        targetPointerNode.size = CGSize(width: pointerSide, height: pointerSide)

        let step = steps[currentStepIndex]
        let isPaneerStep = step.ingredientIdentifier == "paneer"

        let sourceFrame = sourceNode.frame
        
        // Spices in the box are small; point closer to the visual image rather than the bounding box top
        // to avoid the pointer looking like it's floating too high.
        let isSpice = sourceNode.parent === spiceBoxNode
        let targetY = isSpice ? sourceFrame.minY + (sourceFrame.height * 0.65) : sourceFrame.maxY

        // Adjust X offset specifically for cloves (which is index 1 in the spice box grid logic)
        // or generally for spices if they all need a slight nudge.
        var xOffset: CGFloat = 0
        if sourceNode === clovesNode {
             xOffset = -25 // Shift left by 25 points
        } else if sourceNode === bayLeavesNode {
             xOffset = -20 // Shift left by 20 points
        }

        let sourceTopCenter = CGPoint(x: sourceFrame.midX + xOffset, y: targetY)
        let sourceSceneTopCenter = sourceNode.parent?.convert(sourceTopCenter, to: self) ?? sourceTopCenter
        // Use the downward pointer to point at the source items
        sourcePointerNode.position = CGPoint(
            x: sourceSceneTopCenter.x,
            y: sourceSceneTopCenter.y + (pointerSide * 0.45)
        )

        // Pulse only the active (downward) pointer
        if sourcePointerNode.action(forKey: "pointerPulse") == nil {
            let pulse = SKAction.sequence([
                .fadeAlpha(to: 0.45, duration: 0.45),
                .fadeAlpha(to: 1.0, duration: 0.45)
            ])
            sourcePointerNode.run(.repeatForever(pulse), withKey: "pointerPulse")
        }

        // Handle target pointing for paneer step
        if isPaneerStep && activeDraggable != nil {
            // Point at the garlicPlateNode (the target) using point-down
            let targetPos = garlicPlateNode.position
            targetPointerNode.texture = SKTexture(imageNamed: "point-down")
            targetPointerNode.size = CGSize(width: pointerSide, height: pointerSide)
            targetPointerNode.position = CGPoint(
                x: targetPos.x, 
                y: targetPos.y + garlicPlateNode.size.height * 0.5 + (pointerSide * 0.5)
            )
            targetPointerNode.alpha = 1
            targetPointerNode.zPosition = 100 // Ensure it's above everything
            
            if targetPointerNode.action(forKey: "pointerPulse") == nil {
                let pulse = SKAction.sequence([
                    .fadeAlpha(to: 0.45, duration: 0.4),
                    .fadeAlpha(to: 1.0, duration: 0.4)
                ])
                targetPointerNode.run(.repeatForever(pulse), withKey: "pointerPulse")
            }
        } else {
            targetPointerNode.alpha = 0
            targetPointerNode.removeAction(forKey: "pointerPulse")
        }

        // Always show the downward pointer on source items
        sourcePointerNode.alpha = activeDraggable == nil ? 1 : 0
    }

    private func hideStepPointers() {
        sourcePointerNode.alpha = 0
        targetPointerNode.alpha = 0
        hideWokPointer()
    }

    private func showWokPointerForCurrentStep() {
        isWokPointerActiveForCurrentStep = false
        targetPointerNode.removeAllActions()
        targetPointerNode.alpha = 0
    }

    private func showSuccessMessage(text: String) {
        // Now using the ViewModel to show success message on the instruction board
        DispatchQueue.main.async { [weak self] in
            self?.viewModel?.showSuccess(text: text)
        }
    }

    private func hideWokPointer() {
        isWokPointerActiveForCurrentStep = false
        targetPointerNode.alpha = 0
        clearDropTargetEmphasis()
    }

    private func emphasizeDropTargetPointer() {
        if targetPointerNode.action(forKey: "dropEmphasis") != nil { return }
        targetPointerNode.setScale(0.72)
        targetPointerNode.run(.scale(to: 1.0, duration: 0.12))
        targetPointerNode.run(
            .repeatForever(
                .sequence([
                    .group([
                        .scale(to: 1.22, duration: 0.2),
                        .moveBy(x: 0, y: 8, duration: 0.2)
                    ]),
                    .group([
                        .scale(to: 1.0, duration: 0.2),
                        .moveBy(x: 0, y: -8, duration: 0.2)
                    ])
                ])
            ),
            withKey: "dropEmphasis"
        )
    }

    private func clearDropTargetEmphasis() {
        targetPointerNode.removeAction(forKey: "dropEmphasis")
        targetPointerNode.setScale(1)
    }

    private func updateOilDragPreviewIfNeeded() {
        guard activeDraggable === oilNode else {
            setOilDroppingPreview(active: false)
            return
        }

        // Avoid switching at touch start; show only after user has actually dragged.
        let dragDistance = hypot(
            oilNode.position.x - activeHomePosition.x,
            oilNode.position.y - activeHomePosition.y
        )
        guard dragDistance > 24 else {
            setOilDroppingPreview(active: false)
            return
        }

        let dx = oilNode.position.x - cookingSurface.position.x
        let dy = oilNode.position.y - cookingSurface.position.y
        let distance = hypot(dx, dy)
        let nearRadius = max(cookingSurface.size.width, cookingSurface.size.height) * 0.45
        let isNearWok = distance < nearRadius
        setOilDroppingPreview(active: isNearWok)
    }

    private func setOilDroppingPreview(active: Bool) {
        // Guard
        if isOilAddedToWok { return }
        guard isOilDroppingPreviewActive != active else { return }
        
        let textureName: String
        if stateID == "WB" {
            textureName = active ? "Milk-dropping" : "Milk"
        } else {
            textureName = active ? "oil-dropping" : "oil"
        }
        
        oilNode.texture = SKTexture(imageNamed: textureName)
        isOilDroppingPreviewActive = active
        if active {
            showRawOilInWok()
        } else if !isOilAddedToWok {
            hideRawOilInWok()
        }
    }
    
    private func updateWaterDragPreviewIfNeeded() {
        guard activeDraggable === waterNode else {
            setWaterDroppingPreview(active: false)
            return
        }

        // Avoid switching at touch start; show only after user has actually dragged.
        let dragDistance = hypot(
            waterNode.position.x - activeHomePosition.x,
            waterNode.position.y - activeHomePosition.y
        )
        guard dragDistance > 24 else {
            setWaterDroppingPreview(active: false)
            return
        }

        let dx = waterNode.position.x - cookingSurface.position.x
        let dy = waterNode.position.y - cookingSurface.position.y
        let distance = hypot(dx, dy)
        let nearRadius = max(cookingSurface.size.width, cookingSurface.size.height) * 0.45
        let isNearWok = distance < nearRadius
        setWaterDroppingPreview(active: isNearWok)
    }

    private func setWaterDroppingPreview(active: Bool) {
        // If already added, don't allow texture changes anymore
        if isWaterAddedToWok { return }
        guard isWaterDroppingPreviewActive != active else { return }
        
        // Use scene frame width for consistent sizing
        let sceneWidth = self.frame.width
        let baseWidth = sceneWidth * 0.12
        
        let newTextureName = active ? "water-dropping" : "water-mug"
        waterNode.texture = SKTexture(imageNamed: newTextureName)
        
        // Adjust aspect ratio
        if let texture = waterNode.texture {
             let ratio = texture.size().height / texture.size().width
             // Scale up significantly when dropping to match visual weight
             let targetWidth = active ? baseWidth * 1.65 : baseWidth
             waterNode.size = CGSize(width: targetWidth, height: targetWidth * ratio)
        }
        
        // Toggle wok appearance: when pouring water, show the "waterIn-friedOnion" texture
        // and hide the separate fried onions node to avoid duplication.
        if active {
            if stateID == "PB" {
                cookingSurface.texture = SKTexture(imageNamed: "waterIn-friedOnion")
                // Assuming the new wok image includes the onions, we hide the separate node.
                friedOnionsNode?.alpha = 0
                // Also hide raw oil to avoid overlay
                rawOilNode.alpha = 0
            } else if stateID == "WB" {
                // For Bengal syrup, we don't change the texture until it boils.
                // Instead, we show the raw-water image in the wok.
                showRawWaterInWok()
                // Hide raw oil/milk
                rawOilNode.alpha = 0
            }
        } else if !isWaterAddedToWok {
            // Revert to original wok state only if water hasn't been permanently added
            if stateID == "PB" {
                cookingSurface.texture = SKTexture(imageNamed: "wokWithInduction")
                // Restore separate onions
                friedOnionsNode?.alpha = 1.0
                // Restore raw oil
                rawOilNode.alpha = 1.0
            } else if stateID == "WB" {
                hideRawWaterInWok()
                // Restore raw milk if needed
                if !isOilAddedToWok {
                    rawOilNode.alpha = 0
                } else {
                    rawOilNode.alpha = 1.0
                }
            }
        }
        
        isWaterDroppingPreviewActive = active
    }

    private func layoutRawOilInWok() {
        let base = min(cookingSurface.size.width, cookingSurface.size.height)
        rawOilNode.size = CGSize(width: base * 0.26, height: base * 0.16)
        rawOilNode.position = CGPoint(
            x: cookingSurface.position.x,
            y: cookingSurface.position.y + cookingSurface.size.height * 0.08
        )
    }

    private func showRawOilInWok() {
        layoutRawOilInWok()
        rawOilNode.alpha = 1
    }

    private func hideRawOilInWok() {
        rawOilNode.alpha = 0
    }

    private func showRawWaterInWok() {
        let base = min(cookingSurface.size.width, cookingSurface.size.height)
        rawWaterNode.size = CGSize(width: base * 0.26, height: base * 0.16)
        rawWaterNode.position = CGPoint(
            x: cookingSurface.position.x,
            y: cookingSurface.position.y + cookingSurface.size.height * 0.08
        )
        rawWaterNode.alpha = 1
    }

    private func hideRawWaterInWok() {
        rawWaterNode.alpha = 0
    }


    private func nodeForStep(_ step: CookingStep) -> SKSpriteNode? {
        switch step.ingredientIdentifier {
        case "oil":
            return oilNode
        case "cloves":
            return clovesNode
        case "bayLeaves":
            return bayLeavesNode
        case "onion":
            return onionNode
        case "garlic":
            return garlicNode
        case "tomato":
            return tomatoNode
        case "salt":
            return saltNode
        case "turmeric":
            return turmericPowderNode
        case "coriander":
            return corianderPowderNode
        case "redChilly":
            return redChillyPowderNode
        case "vinegar":
            return vinegarPowderNode
        case "sugarCrystals":
            return sugarCrystalsNode
        case "paneer":
            return paneerNode
        case "addBallsToSyrup":
            return paneerNode
        case "chicken":
            return chickenNode
        case "fry", "fry2", "fry3", "meshPaneer", "boilSyrup":
            return spoonNode
        case "water":
            return waterNode
        default:
            return nil
        }
    }

    private func isNode(_ candidate: SKNode, target: SKNode) -> Bool {
        var current: SKNode? = candidate
        while let node = current {
            if node === target { return true }
            current = node.parent
        }
        return false
    }
}
