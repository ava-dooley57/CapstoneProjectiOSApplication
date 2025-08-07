import Foundation

extension Notification.Name {
    
    // Notifies of Ping state change (necessary) for writing to peripherals
    static let didChangePingState = Notification.Name("didChangePingState")
}
