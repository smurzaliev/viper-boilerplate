import Foundation

public protocol NetworkManager {
    // MARK: - Async/Await

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type
    ) async throws -> T

    // MARK: - OLD

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type,
        completionHandler: @escaping (Result<T, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type,
        responseThread: DispatchQueue,
        completionHandler: @escaping (Result<T, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<T, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request(
        _ target: NetworkTarget,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request(
        _ target: NetworkTarget,
        responseThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request(
        _ target: NetworkTarget,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        responseThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest?

    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void,
        refreshIfUnauthenticated: Bool
    ) -> CancellableRequest?
}

public enum ErrorCodes {}

public extension ErrorCodes {
    enum Network {
        static let notValidApi = -2
        static let serialize = -3
    }
}

public protocol CancellableRequest {
    func cancel()
}
