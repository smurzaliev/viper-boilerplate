import UIKit

public protocol Configs {
    var isAppOnMac: Bool { get }
    var isDebug: Bool { get }
    var state: AppConfigurationState { get }
    var device: UIDevice.Model? { get }

    var bundleName: String { get }
    var bundleId: String { get }

    var versionNumberString: String? { get }
    var versionNumberFloat: Float? { get }
    var buildNumberString: String? { get }
    var buildNumberFloat: Float? { get }
    var shortBuildNumberString: String { get }

    // Info.plist
    func getKey(_ key: ConfigsKey) -> String?
    func getUrl(_ key: ConfigsUrl) -> String?
}

public enum AppConfigurationState {
    case Debug, TestFlight, AppStore
}

public enum ConfigsUrl {
    case baseApi
}

public enum ConfigsKey {
    case facebook, google, appMetrica
}
