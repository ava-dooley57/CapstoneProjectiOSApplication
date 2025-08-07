import Foundation

// MODEL: IngredientQuantity for Steps that HAVE an Ingredient?
struct IngredientQuantity: Identifiable, Codable {
    let id = UUID()
    let name: String
    let amount: Double
    let unit: String
}
