import Foundation

// MODEL: Recipe objects that have Steps and Ingredient?
struct Recipe: Identifiable, Codable {
    let id = UUID()
    let title: String
    let steps: [Step]
}
