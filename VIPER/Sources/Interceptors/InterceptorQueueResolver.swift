import Factory
import JWTDecode
import UIKit

public class InterceptorQueueResolver {
    private let lock = NSLock()
    private var isRefreshing = false
    private let refreshTokenQueue = DispatchQueue(label: "TokenRefreshQueueMain", qos: .userInitiated)
//    private var refreshInteractor: RefreshInteractor = .init()
    private var refreshCompletionHandlers: [(Result<String, AppFailure>) -> Void] = []
    @Injected(\.secureStorage) var secureStorage

    func refreshToken(completion: @escaping (Result<String, AppFailure>) -> Void) {
        // Check if token is currently being refreshed
        lock.lock()
        refreshCompletionHandlers.append(completion)

        if isRefreshing {
            // If already refreshing, enqueue the completion handler
            lock.unlock()
            return
        }
        isRefreshing = true
        lock.unlock()
        // Acquire the lock to ensure exclusive access to token refresh
        refreshTokenQueue.async { [weak self] in
            guard let self else { return }
            // Check if refresh token is valid
            guard let accessToken = self.secureStorage.accessToken,
                  let refreshToken = self.secureStorage.refreshToken,
                  let jwtRefresh = try? decode(jwt: refreshToken),
                  !jwtRefresh.expired else {
                self.lock.lock()
                for handler in self.refreshCompletionHandlers {
                    handler(.failure(AppFailure(type: .noAuth)))
                }
                self.refreshCompletionHandlers.removeAll()
                self.secureStorage.clear()
                //NotificationCenter.default.post(name: NSNotification.Name.openLogin, object: nil)
                self.lock.unlock()
                return
            }
            // Perform the token refresh logic
            print("Interceptor refresh request is sending with token: \(refreshToken)")
//            self.refreshInteractor.refreshToken(
//                accessToken: accessToken,
//                refreshToken: refreshToken,
//                responseThread: self.refreshTokenQueue
//            ) { [weak self] response in
//                guard let self else { return }
//                print("Interceptor refresh request received response")
//                self.lock.lock()
//                switch response {
//                case .success(let response):
//                    print("Interceptor refresh tokens are updating: \(response.jwtAccessToken)")
//                    self.secureStorage.accessToken = response.jwtAccessToken
//                    for handler in self.refreshCompletionHandlers {
//                        handler(.success(response.jwtAccessToken))
//                    }
//                case .failure(let error):
//                    print("Interceptor refresh ended with error: \(error.localizedDescription)")
//                    for handler in self.refreshCompletionHandlers {
//                        handler(
//                            .failure(
//                                .init(
//                                    type: .custom(message: error.localizedDescription),
//                                    rawError: error
//                                )
//                            )
//                        )
//                    }
//                }
//                self.refreshCompletionHandlers.removeAll()
//                self.isRefreshing = false
//                self.lock.unlock()
//            }
        }
    }
}

public class AppFailure: Error, CustomStringConvertible, Equatable {
    public enum ErrorType: Equatable {
        case `default`
        case unknown
        case noAuth
        case noInternet
        case custom(message: String)
    }

    public let type: ErrorType
    public let rawError: Error?

    public init(type: ErrorType = .default, rawError: Error? = nil) {
        self.type = type
        self.rawError = rawError
    }

    public var description: String {
        switch type {
        case .unknown:
            return "Refresh"
        case .noAuth:
            return "No auth"
        case .noInternet:
            return "No internet"
        case .custom(let message):
            return message
        default:
            return localizedDescription
        }
    }

    public static func == (lhs: AppFailure, rhs: AppFailure) -> Bool {
        lhs.type == rhs.type
    }
}
