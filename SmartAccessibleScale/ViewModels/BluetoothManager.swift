import Foundation
import CoreBluetooth
import Combine

final class BluetoothManager: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {

    @Published var weight: Int = 0 // This is in grams
    @Published var isConnected = false
    @Published var isPinging = false

    private var central: CBCentralManager!
    private var scalePeripheral: CBPeripheral?
    private var greenLedChar: CBCharacteristic?
    private var redLedChar: CBCharacteristic?
    private var tareChar: CBCharacteristic?
    private var pingChar: CBCharacteristic?
    
    // BLE Characteristics for each "peripheral" on the scale
    private let serviceUUID = CBUUID(string: "4FAFC201-1FB5-459E-8FCC-C5C9C331914B")
    private let weightUUID = CBUUID(string: "BEB5483E-36E1-4688-B7F5-EA07361B26A8")
    private let greenLEDUUID = CBUUID(string: "3F2504E0-4F89-11D3-9A0C-0305E82C3301")
    private let redLEDUUID = CBUUID(string: "6BA7B810-9DAD-11D1-80B4-00C04FD430C8")
    private let tareUUID = CBUUID(string: "9F1CDA04-567E-4C23-99C6-92C3C9980DB1")
    private let pingUUID = CBUUID(string: "d9b1f0e3-4c2a-4f1b-9d7e-8a3c5b2f6e91")

    // Init for recieving BLE Characteristics
    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: nil)
    }


    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard central.state == .poweredOn else { return }
        central.scanForPeripherals(withServices: [serviceUUID])
    }

    // Verify inital connection
    func centralManager(_ central: CBCentralManager,
                        didDiscover p: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber)
    {
        scalePeripheral = p
        scalePeripheral?.delegate = self
        central.stopScan()
        central.connect(p)
    }
    
    // Verify connectivity of scale
    func centralManager(_ central: CBCentralManager,
                        didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([serviceUUID])
        isConnected = true
    }
    
    // Reconnecting if scale is disconnected
    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        isConnected = false
        central.connect(peripheral, options: nil)
    }

    // Allows the following BLE Characteristics to be discovered
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
      guard let svc = peripheral.services?.first(where: { $0.uuid == serviceUUID }) else { return }
      peripheral.discoverCharacteristics(
        [weightUUID, greenLEDUUID, redLEDUUID, tareUUID, pingUUID],
        for: svc
      )
    }

    // Prints list in console of discovered services (debugging)
    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        print("Discovered characteristics for service \(service.uuid):")
        for ch in service.characteristics ?? [] {
            print("  => \(ch.uuid) properties: \(ch.properties)")
            switch ch.uuid {
            case weightUUID:
                peripheral.setNotifyValue(true, for: ch)
            case greenLEDUUID:
                greenLedChar = ch
            case redLEDUUID:
                redLedChar = ch
            case tareUUID:
                tareChar = ch
            case pingUUID:
                pingChar = ch
                peripheral.setNotifyValue(true, for: ch)
            default:
                print("    (unhandled) \(ch.uuid)")
            }
        }
    }

    // Verify that BLE Characteristic for weight is updated/fetched
    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
      guard let data = characteristic.value else { return }

      if characteristic.uuid == weightUUID {
        if data.count >= 4 {
          let raw = data.withUnsafeBytes { $0.load(as: UInt32.self) }
          let grams = Int(Float32(bitPattern: raw))
          DispatchQueue.main.async { self.weight = grams }
        }
      } else if characteristic.uuid == pingUUID, let byte = characteristic.value?.first {
          let isPinging = (byte == 1)
          DispatchQueue.main.async {
              self.isPinging = isPinging
              NotificationCenter.default.post(name: .didChangePingState, object: nil, userInfo: ["isPinging": isPinging])
          }
      }
    }
    
    // Catching errors in writing for characteristics (see thru log)
    func peripheral(_ peripheral: CBPeripheral,
                    didWriteValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let err = error {
            print("Write failed for \(characteristic.uuid):", err)
        } else {
            print("Write succeeded for \(characteristic.uuid)")
        }
    }
    
    func writeGreenLED(on: Bool) {
      guard let ch = greenLedChar else { return }
      let data = Data([on ? 1 : 0])
      scalePeripheral?.writeValue(data, for: ch, type: .withResponse)
    }
    
    func writeRedLED(on: Bool) {
      guard let ch = redLedChar else { return }
      scalePeripheral?.writeValue(Data([on ? 1 : 0]), for: ch, type: .withResponse)
    }
    
    func tare() {
      guard let ch = tareChar else { return }
      scalePeripheral?.writeValue(Data([1]), for: ch, type: .withResponse)
    }
    
    func startPing() {
        guard let ch = pingChar else { return }
        scalePeripheral?.writeValue(Data([1]), for: ch, type: .withResponse)
        DispatchQueue.main.async {
            self.isPinging = true
        }
    }

    func stopPing() {
        guard let ch = pingChar else { return }
        scalePeripheral?.writeValue(Data([0]), for: ch, type: .withResponse)
        DispatchQueue.main.async {
            self.isPinging = false
        }
    }
}
