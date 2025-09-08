import Foundation

protocol UserStorage: AnyObject {
    var configuration: Configuration { get }
    var secureStorageKey: String? { get set }
    var baseUrl: String? { get set }
}

final class UserStorageImpl: UserStorage {
    private enum Keys: String {
        case secureStorageKey, baseUrl
    }

    private let storage = UserDefaults.standard
    public var configuration: Configuration = .init()

    // MARK: - fields

    var secureStorageKey: String? {
        get { return storage.string(forKey: Keys.secureStorageKey.rawValue) }
        set { storage.set(newValue, forKey: Keys.secureStorageKey.rawValue) }
    }
    
    var baseUrl: String? {
        get { return storage.string(forKey: Keys.baseUrl.rawValue) }
        set { storage.set(newValue, forKey: Keys.baseUrl.rawValue) }
    }

    init() {
        getConfigurations()
    }

    private func getConfigurations() {
        if let url = Bundle.main.url(forResource: "Config", withExtension: "plist") {
            do {
                let data = try Data(contentsOf: url)

                let decoder = PropertyListDecoder()
                let configurationP = try decoder.decode(Configuration.self, from: data)
                configuration = configurationP
            } catch {
                print(error.localizedDescription)
            }
        }
    }
}
