import Foundation

struct CookingStep: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let instruction: String
    let ingredientLabel: String
}
