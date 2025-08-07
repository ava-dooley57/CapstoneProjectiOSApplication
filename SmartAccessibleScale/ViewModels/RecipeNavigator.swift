import Combine

final class RecipeNavigator: ObservableObject {
    @Published private(set) var currentIndex = 0
    let recipe: Recipe
    private(set) var scaleFactor: Double = 1.0

    init(recipe: Recipe) {
        self.recipe = recipe
    }

    var displayedSteps: [Step] {
        recipe.steps.enumerated().map { (_, step) in
            guard let iq = step.ingredient else { return step }
            let scaledAmount = iq.amount * scaleFactor
            let scaledIQ = IngredientQuantity(name: iq.name, amount: scaledAmount, unit: iq.unit)
            return Step(id: step.id, instruction: step.instruction, ingredient: scaledIQ)
        }
    }

    var currentStep: Step {
        displayedSteps[currentIndex]
    }

    var isAtEnd: Bool {
        currentIndex >= displayedSteps.count - 1
    }

    func goNext() {
        guard !isAtEnd else { return }
        currentIndex += 1
    }

    func goBack() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
    }

    func applyScale(usingAddedWeight added: Double) {
        guard let required = currentStep.ingredient?.amount,
                required > 0 else { return }
        scaleFactor = added / required
    }

    func resetScale() {
        scaleFactor = 1.0
    }
}

