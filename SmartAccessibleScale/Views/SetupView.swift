import SwiftUI

struct SetupView: View {
    @EnvironmentObject var vm: BluetoothManager

    var body: some View {
        VStack(spacing: 32) {
            Text(vm.isConnected ? "Connected" : "Scanning…")
                .foregroundStyle(vm.isConnected ? .green : .red)
                .font(.system(size: 30, weight: .bold))
                .padding(8)

            Text("\(vm.weight) g")
                .font(.system(size: 64, weight: .bold))
            
            Button("Tare Scale") {
                vm.tare()
            }
            .font(.system(size: 24, weight: .bold))
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            .accessibilityLabel("Tare Scale")
            .accessibilityHint("Zero the scale before use")
            
            Button(vm.isPinging ? "Stop Ping" : "Ping Scale") {
                if vm.isPinging {
                    vm.stopPing()
                    vm.writeGreenLED(on: false)
                } else {
                    vm.startPing()
                    vm.writeGreenLED(on: true)
                }
            }
            .font(.system(size: 24, weight: .bold))
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(10)
            .accessibilityLabel("Start/Stop Pinging Scale")
            .accessibilityHint("Start/Stop Pinging Scale")
            
        }
        
        .onAppear() {
            UIAccessibility.post(notification: .announcement,
                                 argument: "Press the EN button on the scale to connect via the application. Here you can tare the scale or ping the scale as well.")
            
            // Will ONLY speak in in-system voice over is NOT active
            if !UIAccessibility.isVoiceOverRunning {
                SpeechHelper.shared.speak("Press the EN button on the scale to connect via the application. Here you can tare the scale or ping the scale as well.")
            }
        }
        
        // Loose function to audibly notify user when their scale has connected
        .onChange(of: vm.isConnected) { connected in
            guard connected else { return }
            let msg = "Connected"
            UIAccessibility.post(notification: .announcement, argument: msg)
            if !UIAccessibility.isVoiceOverRunning {
                SpeechHelper.shared.speak(msg)
            }
        }
        
        .padding()
    }
}
