import SwiftUI

struct RecipeListView: View {
    @EnvironmentObject var vm: BluetoothManager
    @EnvironmentObject var loadedRecipes: RecipeReader
    
    var body: some View {
        List(loadedRecipes.recipes) { recipe in
            
            NavigationLink {
                StepView(navigator: RecipeNavigator(recipe: recipe))
            } label: {
                Text(recipe.title)
            }
            .font(.system(size: 30, weight: .bold))
            .padding(8)
            .accessibilityLabel(recipe.title)
        }
        
        // Make sure that, anytime this screen is open, all LEDs are forced to OFF
        .onAppear {
            vm.writeGreenLED(on: false)
            vm.writeRedLED(on: false)
            speakRecipeList()
        }
        .navigationTitle("Recipes")
        .font(.system(size: 40, weight: .bold))
        .multilineTextAlignment(.center)
        .accessibilityLabel("Recipes")
        
        Button("Speak Recipes") {
            speakRecipeList()
        }
        .font(.system(size: 24, weight: .bold))
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.yellow)
        .foregroundColor(.black)
        .cornerRadius(10)
        .accessibilityLabel("Read recipe list")
        .accessibilityHint("Announces all available recipes")
    }
    private func speakRecipeList() {
        let titles = loadedRecipes.recipes.map { $0.title }
        guard !titles.isEmpty else { return }

        // Build the phrase for speech helper to speak
        let list: String
        if titles.count == 1 {
            list = titles[0]
        } else if titles.count == 2 {
            list = "\(titles[0]) and \(titles[1])"
        } else {
            let allButLast = titles.dropLast().joined(separator: ", ")
            list = "\(allButLast), and \(titles.last!)"
        }

        let phrase = "Recipes available: \(list)."
        UIAccessibility.post(notification: .announcement, argument: phrase)
        
        // ONLY speaks when in-system voice over is NOT active
        if !UIAccessibility.isVoiceOverRunning {
            SpeechHelper.shared.speak(phrase)
        }
    }
    
}

struct RecipeListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            RecipeListView()
        }
    }
}
