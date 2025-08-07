import Foundation

// MODEL: Steps in Recipes, may or may not include an Ingredient?
struct Step: Identifiable, Codable {
    let id: Int
    let instruction: String
    let ingredient: IngredientQuantity?
}
