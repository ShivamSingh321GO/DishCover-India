import Foundation
import Combine

class CookingViewModel: ObservableObject {
    @Published var dishName: String = ""
    @Published var currentInstruction: String = ""
    @Published var checklist: [ChecklistItem] = []
    @Published var isCookingCompleted: Bool = false
    @Published var successMessage: String = ""
    
    private var successMessageTimer: Timer?
    
    struct ChecklistItem: Identifiable, Equatable {
        let id = UUID()
        let text: String
        var isCompleted: Bool = false
    }
    
    func update(instruction: String, checklist: [String]) {
        self.currentInstruction = instruction
      
        self.checklist = checklist.map { ChecklistItem(text: $0) }
    }
    
    func completeCooking() {
        self.isCookingCompleted = true
        self.currentInstruction = "Dish complete! Well cooked."
        self.checklist = []
    }
    
    func markAllItemsCompleted() {
        for i in 0..<checklist.count {
            checklist[i].isCompleted = true
        }
    }
    
    func showSuccess(text: String) {
        successMessageTimer?.invalidate()
        self.successMessage = text
        
        successMessageTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.successMessage = ""
            }
        }
    }
    
    func reset() {
        self.isCookingCompleted = false
        self.currentInstruction = ""
        self.checklist = []
        self.successMessage = ""
        successMessageTimer?.invalidate()
    }
}
