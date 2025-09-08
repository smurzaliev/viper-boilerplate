import Factory
import Foundation
import KeychainSwift

protocol SecureStorage: AnyObject {
    var accessToken: String? { get set }
    var refreshToken: String? { get set }
    func clear()
}

public final class SecureStorageImpl: SecureStorage {
    private enum Keys: String {
        case accessToken, refreshToken
    }

    private let keychain: KeychainSwift!
    private let salt = "cHaBoCk_630!"

    init(userStorage: UserStorage) {
        if let key = userStorage.secureStorageKey {
            self.keychain = .init(keyPrefix: key)
        } else { // logic to store new data when app reinstalled
            let key = UUID().uuidString
            userStorage.secureStorageKey = key
            self.keychain = .init(keyPrefix: key)
            keychain.clear()
        }
    }

    // MARK: - Helper functions

    private func saveObjectForKey<T: Encodable>(_ key: Keys, obj: T) {
        guard let data = dataFromDecodable(obj) else { return }
        keychain.set(data, forKey: key.rawValue, withAccess: nil)
    }

    private func dataFromDecodable<T: Encodable>(_ obj: T) -> Data? {
        return try? JSONEncoder().encode(obj)
    }

    private func parseObjectFromKey<T: Decodable>(_ key: Keys) -> T? {
        guard let data = keychain.getData(key.rawValue)
        else { return nil }
        return parseObjectFromData(data)
    }

    private func parseObjectFromData<T: Decodable>(_ data: Data) -> T? {
        return try? JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - get set

    var accessToken: String? {
        get {
            parseObjectFromKey(.accessToken)
        }
        set {
            saveObjectForKey(.accessToken, obj: newValue)
        }
    }

    var refreshToken: String? {
        get {
            parseObjectFromKey(.refreshToken)
        }
        set {
            saveObjectForKey(.refreshToken, obj: newValue)
        }
    }

    func clear() {
        keychain.clear()
    }
}
