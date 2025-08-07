import SwiftUI

struct StepView: View {
    @StateObject var navigator: RecipeNavigator
    @EnvironmentObject var vm: BluetoothManager
    @Environment(\.dismiss) private var dismiss
    @State private var isWeightReached = false
    @State private var pingTask: Task<Void, Never>?

    // Function to batch reset the LED state
    private func resetLEDsAndState() {
        isWeightReached = false
        if navigator.currentStep.ingredient != nil {
            vm.writeGreenLED(on: true)
            vm.writeRedLED(on: false)
        } else {
            vm.writeGreenLED(on: false)
            vm.writeRedLED(on: false)
        }
    }

    // Injects the correct direct phrase into the text on screen and speech helper
    private var directInstructions: String {
        guard let iq = navigator.currentStep.ingredient else { return "" }
        return isWeightReached
            ? "All done adding \(iq.name)!"
            : "Keep adding \(iq.name)!"
    }
    
    // Builds sentence to speak the current screen of instructions
    private func fullSpokenInstruction() -> String {
        let stepText = navigator.currentStep.instruction

        var parts: [String] = []
        parts.append(stepText)

        if let iq = navigator.currentStep.ingredient {
            let required = formattedAmount(iq.amount)
            let added = formattedAmount(Double(vm.weight))
            parts.append("Required: \(required) \(iq.unit) of \(iq.name).")
            parts.append("Added so far: \(added) \(iq.unit).")
            if isWeightReached {
                parts.append("... All done adding \(iq.name)!")
            } else {
                parts.append("... Keep adding \(iq.name)!")
            }
        }

        return parts.joined(separator: " ")
    }


    var body: some View {
        let step = navigator.currentStep
        let requiredWeight = navigator.currentStep.ingredient?.amount

        VStack(spacing: 24) {
            Text(navigator.recipe.title)
                .font(.system(size: 35, weight: .bold))
                .padding(8)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel("Recipe: \(navigator.recipe.title)")

            Text(step.instruction)
                .font(.system(size: 30, weight: .bold))
                .padding(8)
                .accessibilityLabel("Instruction")
                .accessibilityValue(step.instruction)

            if let iq = step.ingredient {
                Text("\(formattedAmount(iq.amount)) \(iq.unit) \(iq.name) required")
                    .font(.system(size: 30, weight: .bold))
                    .padding(8)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(6)

                let addedGrams = Int(vm.weight)
                Text("\(addedGrams) \(iq.unit) \(iq.name) added")
                    .font(.system(size: 30, weight: .bold))
                    .padding(8)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(6)

                Text(directInstructions)
                    .font(.system(size: 35, weight: .bold))
                    .padding(8)
                    .accessibilityLabel(directInstructions)
            }

            HStack(spacing: 16) {
                Button("Back") {
                    navigator.goBack()
                }
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(10)
                .disabled(navigator.currentIndex == 0)
                .accessibilityLabel("Back")
                .accessibilityHint("Go to previous step")

                Button("Scale") {
                    guard let required = navigator.currentStep.ingredient?.amount, required > 0 else { return }
                    let actual = Double(vm.weight)
                    navigator.applyScale(usingAddedWeight: actual)
                    resetLEDsAndState()
                    vm.tare()
                    navigator.goNext()
                }
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                .accessibilityLabel("Scale Recipe")
                .accessibilityHint("Scale the rest of your recipe using the added weight")
                
                Button("Read Instruction") {
                    let toSpeak = fullSpokenInstruction()
                    UIAccessibility.post(notification: .announcement, argument: toSpeak)
                    SpeechHelper.shared.speak(toSpeak)
                }
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.yellow)
                .foregroundColor(.black)
                .cornerRadius(10)
                .accessibilityLabel("Speak")
                .accessibilityHint("Read instructions aloud")
                
                if !navigator.isAtEnd {
                    Button("Next") {
                        if navigator.currentStep.ingredient != nil {
                            vm.tare()
                        }
                        navigator.goNext()
                    }
                    .font(.system(size: 24, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .accessibilityLabel("Next")
                    .accessibilityHint("Go to next step")
                    
                } else {
                    Button("Finish") {
                        dismiss()
                    }
                    .font(.system(size: 24, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .accessibilityLabel("Finish Recipe")
                    .accessibilityHint("Finish current recipe")
                }
            }
        }
        
        // When view opens, reset LEDs, read instructions allowed (if no voice over)
        .onAppear {
            resetLEDsAndState()
            UIAccessibility.post(notification: .announcement,
                                 argument: navigator.currentStep.instruction)
            if !UIAccessibility.isVoiceOverRunning {
                SpeechHelper.shared.speak(navigator.currentStep.instruction)
            }
        }
        
        // When moved to new step, reset LEDs, read instructions allowed (if no voice over)
        .onChange(of: navigator.currentIndex) { _ in
            resetLEDsAndState()
            UIAccessibility.post(notification: .announcement,
                                 argument: navigator.currentStep.instruction)
            if !UIAccessibility.isVoiceOverRunning {
                SpeechHelper.shared.speak(navigator.currentStep.instruction)
            }

        }
        
        // When weight logs a change, update isWeightReached accordingly
        .onChange(of: vm.weight) { newWeight in
            guard let required = navigator.currentStep.ingredient?.amount else { return }
            let threshold = max(0, required - 10.0)
            if !isWeightReached && Double(newWeight) >= threshold {
                isWeightReached = true
            }
        }

        // When isWeightReached changes, reset LEDs...
        .onChange(of: isWeightReached) { reached in
            guard navigator.currentStep.ingredient != nil else {
                vm.writeGreenLED(on: false)
                vm.writeRedLED(on: false)
                return
            }
            
            // ... write green OFF, red ON, notify via voice over, begin ping...
            if reached {
                vm.writeGreenLED(on: false)
                vm.writeRedLED(on: true)
                UIAccessibility.post(notification: .announcement, argument: "Stop adding \(navigator.currentStep.ingredient?.name ?? "")")
                
                // ... cancel current ping if still running from setup...
                pingTask?.cancel()
                pingTask = Task {
                    vm.startPing()
                    
                    // ... add 1.5s delay (approx. two beeps) and stop ping
                    try? await Task.sleep(nanoseconds: UInt64(1.5 * 1_000_000_000))
                    vm.stopPing()
                }
            } else {
                vm.writeGreenLED(on: true)
                vm.writeRedLED(on: false)
                UIAccessibility.post(notification: .announcement, argument: "Keep adding \(navigator.currentStep.ingredient!.name)")

                // If ping is interupted (weight drops below threshold again, scale deviates), stop ping
                pingTask?.cancel()
                vm.stopPing()
            }
        }
        
        // Stop ping when view is closed (similar to reseting LEDs)
        .onDisappear {
            pingTask?.cancel()
            vm.stopPing()
        }
        .padding()
    }
    
    private func formattedAmount(_ amount: Double) -> String {
        if amount.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", amount)
        } else {
            return String(format: "%.2f", amount)
        }
    }
    
}

