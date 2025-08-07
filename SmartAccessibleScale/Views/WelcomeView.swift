import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var vm: BluetoothManager
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                
                Text("Smart Accessible Kitchen Scale")
                    .font(.system(size: 40, weight: .bold))
                    .multilineTextAlignment(.center)
                    .accessibilityLabel("Smart Accessible Kitchen Scale")

                NavigationLink(destination: RecipeListView()) {
                    Text("Search Recipes")
                        .font(.system(size: 30, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .accessibilityLabel("Search Recipes")
                        .accessibilityHint("Search a list of provided recipes")
                }

                NavigationLink(destination: SetupView()) {
                    Text("Setup Scale")
                        .font(.system(size: 30, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .accessibilityLabel("Setup Scale")
                        .accessibilityHint("Connect, tare, and ping scale")
                }
            }
            
            // When view opens, announce custom title screen text if no in-system voice over active
            .onAppear() {
                UIAccessibility.post(notification: .announcement,
                                     argument: "Welcome to the Smart Accessible Kitchen Scale! Here you can search for recipes and set up your scale.")
                if !UIAccessibility.isVoiceOverRunning {
                    SpeechHelper.shared.speak("Welcome to the Smart Accessible Kitchen Scale! Here you can search for recipes and set up your scale.")
                }
            }
            .padding()
        }
    }
}

struct WelcomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            WelcomeView()
        }
    }
}
