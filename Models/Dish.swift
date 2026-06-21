import Foundation

struct Dish: Codable, Identifiable, Hashable {
    let id: String
    let stateID: String
    let name: String
    let imageName: String
    let subtitle: String
    let history: String
    let ingredients: [String]
    let steps: [CookingStep]
}
