import Foundation
import SystemConfiguration

public class NetworkConnectionManager {
    fileprivate enum Constants {
        static let timeInterval: TimeInterval = 3
    }

    private let queue = DispatchQueue(label: "network-monitor")
    private var timer: Timer?

    deinit {
        timer?.invalidate()
    }

    public func isNetworkAvailable() -> Bool {
        var zeroAddress = sockaddr_in()
        zeroAddress.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        zeroAddress.sin_family = sa_family_t(AF_INET)

        guard let defaultRouteReachability = withUnsafePointer(to: &zeroAddress, {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                SCNetworkReachabilityCreateWithName(nil, $0)
            }
        }) else {
            return false
        }

        var flags: SCNetworkReachabilityFlags = []
        if !SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags) {
            return false
        }

        let isReachable = flags.contains(.reachable)
        let needsConnection = flags.contains(.connectionRequired)
        return isReachable && !needsConnection
    }

    public func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: Constants.timeInterval, repeats: true, block: { [weak self] _ in
            guard let self else { return }
            self.queue.async {
                if !self.isNetworkAvailable() {
                    //NotificationCenter.default.post(name: NSNotification.Name.internetConnectionError, object: nil)
                }
            }
        })
    }
}
