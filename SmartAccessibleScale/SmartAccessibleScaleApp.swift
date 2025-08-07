import SwiftUI

@main
struct SmartScaleApp: App {
    @StateObject private var bluetoothManager = BluetoothManager()
    @StateObject private var loadedRecipes = RecipeReader()

    var body: some Scene {
        WindowGroup {
            WelcomeView()
              .environmentObject(bluetoothManager)
              .environmentObject(loadedRecipes)
        }
    }
}

