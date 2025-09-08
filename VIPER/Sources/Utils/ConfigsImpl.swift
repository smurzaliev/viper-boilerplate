import Foundation
import UIKit

class ConfigsImpl: Configs {
    private enum Keys {
        static let testflightPath = "sandboxReceipt"
        
        static let kBundleName = "CFBundleName"
        static let kBundleVersion = "CFBundleVersion"
        static let kBundleShortVersion = "CFBundleShortVersionString"
    }
    
    // This is private because the use of 'appConfiguration' is preferred.
    private var isTestFlight: Bool {
        Bundle.main.appStoreReceiptURL?.lastPathComponent == Keys.testflightPath
    }
    
    private func getBundleString(_ key: String) -> String? {
        return Bundle.main.object(forInfoDictionaryKey: key) as? String
    }
    
    public init() {}
    
    // detect mac m1 run iPhone apps
    public var isAppOnMac: Bool {
        guard #available(iOS 14.0, *), ProcessInfo.processInfo.isiOSAppOnMac
        else { return false }
        return true
    }
    
    // This can be used to add debug statements.
    public var isDebug: Bool {
#if DEBUG
        return true
#else
        return false
#endif
    }
    
    public var state: AppConfigurationState {
        if isTestFlight {
            return .TestFlight
        } else if isDebug {
            return .Debug
        } else {
            return .AppStore
        }
    }
    
    var device: UIDevice.Model? { return UIDevice.current.device }
    
    var bundleId: String { return Bundle.main.bundleIdentifier ?? "Unknown" }
    var bundleName: String { return getBundleString(Keys.kBundleName) ?? "Unknown" }
    
    var versionNumberString: String? {
        return getBundleString(Keys.kBundleShortVersion)
    }
    
    var versionNumberFloat: Float? {
        guard let value = versionNumberString else { return nil }
        return NSString(string: value).floatValue
    }
    
    var buildNumberString: String? {
        return getBundleString(Keys.kBundleVersion)
    }
    
    var buildNumberFloat: Float? {
        guard let value = buildNumberString else { return nil }
        return NSString(string: value).floatValue
    }
    
    var shortBuildNumberString: String {
        // Scrape the full build number to remove anything appended after the build number (such as the feature branch name)
        let buildNumber = buildNumberString ?? ""
        let characterSet = CharacterSet(charactersIn: ".+?(?=-)")
        let components = buildNumber.components(separatedBy: characterSet)
        return components.first ?? buildNumber
    }
    
    // MARK: - Configs
    
    // Data read from Release, Debug files under /SupportingFiles/Configurations/
    // To access them need to copy keys as accessors in Info.plist
    
    func getUrl(_ key: ConfigsUrl) -> String? {
        let path = getDictKey(key)
        return getBundleString(path)
    }
    
    func getKey(_ key: ConfigsKey) -> String? {
        let path = getDictKey(key)
        return getBundleString(path)
    }
    
    private func getDictKey(_ key: ConfigsUrl) -> String {
        switch key {
        case .baseApi: return "URL_BASE"
        }
    }
    
    private func getDictKey(_ key: ConfigsKey) -> String {
        switch key {
        case .facebook: return "FACEBOOK_ID"
        case .google: return "GOOGLE_ID"
        case .appMetrica: return "APPMETRICA_KEY"
        }
    }
}
