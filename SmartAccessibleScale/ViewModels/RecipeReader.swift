import Foundation
import Combine

final class RecipeReader: ObservableObject {
  @Published var recipes: [Recipe] = []

  init() {
    loadRecipes()
  }

  private func loadRecipes() {
    guard let url = Bundle.main.url(forResource: "recipes", withExtension: "json") else {
      print("recipes.json not found in application package!")
      return
    }
    do {
      let data = try Data(contentsOf: url)
      let decoded = try JSONDecoder().decode([Recipe].self, from: data)
      self.recipes = decoded
    } catch {
      print("Could not load recipes from recipes.json:", error)
    }
  }
}
