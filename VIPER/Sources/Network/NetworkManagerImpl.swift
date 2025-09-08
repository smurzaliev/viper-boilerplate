import Factory
import Foundation
import UIKit

final class NetworkManagerImpl: NetworkManager {
    enum Headers {
        static let Authorization = "Authorization"
        static let accept = "accept"
        static let ContentType = "Content-Type"
        static let applicationJson = "application/json"
        static let Unauthenticated = "Unauthenticated."
    }

    private let networkSession: NetworkSession

    let encoder = JSONEncoder()
    let snakeDecoder = SnakeCaseJSONDecoder()
    let decoder = JSONDecoder()
    @Injected(\.interceptorQueueResolver) var interceptorQueueResolver
    @Injected(\.secureStorage) var secureStorage
    @Injected(\.userStorage) var userStorage

    init(
        networkSession: NetworkSession
    ) {
        self.networkSession = networkSession
    }

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type
    ) async throws -> T {
        return try await withTaskCancellationHandler(operation: {
            try await withCheckedThrowingContinuation { continuation in
                self.request(target, decode: decodable) { result in
                    switch result {
                    case .success(let data):
                        continuation.resume(returning: data)
                    case .failure(let error):
                        continuation.resume(throwing: error)
                    }
                }
            }
        }, onCancel: {
//            Task { current?.cancel() } // todo: use https://stackoverflow.com/a/70416311
        })
    }

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type,
        completionHandler: @escaping (Result<T, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, decode: decodable, responseThread: .main, completionHandler: completionHandler)
    }

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type,
        responseThread: DispatchQueue,
        completionHandler: @escaping (Result<T, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, decode: decodable, responseThread: responseThread, errorThread: .main, completionHandler: completionHandler)
    }

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<T, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, decode: decodable, responseThread: responseThread, errorThread: errorThread, completionHandler: completionHandler, refreshIfUnauthenticated: true)
    }

    @discardableResult
    func request<T: Decodable>(
        _ target: NetworkTarget,
        decode decodable: T.Type,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<T, Error>) -> Void,
        refreshIfUnauthenticated: Bool
    ) -> CancellableRequest? {
        guard let urlRequest = buildRequestFrom(target)
        else {
            print("\n\n__REQUEST_ target failed due to wrong base url:", target, "\n\n")

            let domain = (userStorage.baseUrl ?? "") + target.commonPath + target.path
            completionHandler(.failure(
                NSError.init(domain: domain, code: ErrorCodes.Network.notValidApi)
            ))
            return nil
        }
        print("\n\n__REQUEST_ Start url:", urlRequest.httpMethod ?? "", urlRequest.url?.absoluteString ?? "nil", "\ntarget:", target, "\nbody:", urlRequest, "\n\n")

        let requestTask = networkSession.loadData(with: urlRequest) { [weak self] data, response, error in
            guard let self else { return }
            guard let httpResponse = response as? HTTPURLResponse,
                  let data // Check valid response
            else {
                if (error as? URLError)?.code == URLError.Code.cancelled || (error as? NSError)?.code == NSURLErrorCancelled {
                    // canceled, do nothing
                    print("\n__REQUEST_ cancelled", String.init(describing: error), "\n\n")
                    return
                }
                let error = error ?? self.buildError(message: "Strings.Request.failed", url: urlRequest.url)
                print("\n__REQUEST_ Main _error:", error, "response:", String(describing: response), "\n\n")
                errorThread.async { completionHandler(.failure(error)) }
                return
            }
            // Check status code
            guard 200..<300 ~= httpResponse.statusCode
            else {
                // handle error code
                let parsed = try? self.decoder.decode(ErrorResponse.self, from: data)
                if refreshIfUnauthenticated, httpResponse.statusCode == 401 || parsed?.message == Headers.Unauthenticated { // retry request
                    self.interceptorQueueResolver.refreshToken { [weak self] result in
                        switch result {
                        case .success:
                            self?.request(target, decode: decodable, responseThread: responseThread, errorThread: errorThread, completionHandler: completionHandler, refreshIfUnauthenticated: false)
                            return
                        case .failure(let error):
                            self?.secureStorage.clear()
                            //NotificationCenter.default.post(name: NSNotification.Name.openLogin, object: nil)
                            errorThread.async { completionHandler(.failure(error)) }
                            return
                        }
                    }
                    print("\n__REQUEST_ ErrorBody went to refreshToken parsed: ", String(describing: parsed), "_httpResponse: ", httpResponse, "\n__data:", String(decoding: data, as: UTF8.self), "\n\n")
                } else {
                    let error: Error!
                    if let value = parsed {
                        error = self.buildError(
                            code: httpResponse.statusCode,
                            message: value.message,
                            url: urlRequest.url
                        )
                    } else {
                        error = self.buildError(
                            code: httpResponse.statusCode,
                            message: "Strings.Request.serializeFailed",
                            url: urlRequest.url
                        )
                    }
                    errorThread.async { completionHandler(.failure(error)) }
                    print("\n__REQUEST_ ErrorBody url:", urlRequest.url?.absoluteString ?? "nil", "\n failed:", String(describing: parsed), " _httpResponse:", httpResponse, "\n__data:", String(decoding: data, as: UTF8.self), "\n\n")
                }
                return
            }

            // parse response body
            print("\n__REQUEST_ SuccessBody _JSONDecoder url:", urlRequest.url?.absoluteString ?? "nil", "\n")
            if let parsed = try? self.snakeDecoder.decode(decodable, from: data) {
                responseThread.async { completionHandler(.success(parsed)) }
                print("\(parsed)\n\n")
            } else {
                do {
                    let parsed = try self.decoder.decode(decodable, from: data)
                    responseThread.async { completionHandler(.success(parsed)) }
                    print("\(parsed)\n\n")
                } catch {
                    let displayError = self.buildError(message: "Strings.Request.serializeFailed", url: urlRequest.url)
                    errorThread.async { completionHandler(.failure(displayError)) }
                    print("_serialize failed error:", error, "\n data:", String(decoding: data, as: UTF8.self), "\n\n")
                }
            }
        }

        return requestTask
    }

    private func buildUrlFrom(_ target: NetworkTarget) -> URL? { // TODO: move to separate class
        guard var url = URL.init(string: (userStorage.baseUrl ?? "").replacingOccurrences(of: "\\", with: ""))
        else { return nil }
        if !target.commonPath.isBlank {
            url.appendPathComponent(target.commonPath)
        }
        if !target.path.isBlank {
            url.appendPathComponent(target.path)
        }
        return url
    }

    private func buildRequestFrom(_ target: NetworkTarget) -> URLRequest? { // TODO: move to separate class
        guard let url = buildUrlFrom(target),
              var components = URLComponents.init(string: url.absoluteString)
        else { return nil }
        if target.method == .get {
            components.queryItems = target.params?.compactMap(urlQueryItemFromDict)
        }
        var request = URLRequest.init(
            url: components.url ?? url,
            cachePolicy: .reloadIgnoringCacheData,
            timeoutInterval: target.timeout
        )
        // post, get, delete, put
        request.httpMethod = target.method.rawValue

        // Basic Headers
        let accessToken = secureStorage.accessToken
        request.setValue("Bearer \(accessToken ?? "")", forHTTPHeaderField: Headers.Authorization)
        print("ACCESS TOKEN IN SECURE STORAGE: ", accessToken ?? "")
        request.setValue(Headers.applicationJson, forHTTPHeaderField: Headers.accept)

        target.additionalHeaders?.forEach { item in
            request.setValue(item.value, forHTTPHeaderField: item.key)
        }

        // Parameters
        if target.method != .get, let params = target.params, !params.isEmpty {
            request.setValue(Headers.applicationJson, forHTTPHeaderField: Headers.ContentType)
            let paramsEncoded = params.mapValues { AnyEncodable.init($0) }
            request.httpBody = try? encoder.encode(paramsEncoded)
        }

        return request
    }

    func urlQueryItemFromDict(_ item: (key: String, value: Any)) -> URLQueryItem? {
        guard let value = AnyEncodable.init(item.value).descriptionOptional,
              !value.isBlank, value != "nil"
        else { return nil }
        return URLQueryItem.init(name: item.key, value: value)
    }

    func buildError(
        code: Int = 0,
        message: String,
        url: URL?,
        additional: [String: Any] = [:]
    ) -> Error {
        var userInfo: [String: Any] = additional
        userInfo[NSDebugDescriptionErrorKey] = userInfo[NSLocalizedDescriptionKey]
        if userInfo[NSLocalizedDescriptionKey] == nil {
            userInfo[NSLocalizedDescriptionKey] = message
        }
        return NSError.init(
            domain: url?.absoluteString ?? "",
            code: code,
            userInfo: userInfo
        )
    }
}

// RequestWithoutResponseData
extension NetworkManagerImpl {
    @discardableResult
    func request(
        _ target: NetworkTarget,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, responseThread: .main, completionHandler: completionHandler)
    }

    @discardableResult
    func request(
        _ target: NetworkTarget,
        responseThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, responseThread: responseThread, errorThread: .main, completionHandler: completionHandler)
    }

    @discardableResult
    func request(
        _ target: NetworkTarget,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, responseThread: responseThread, errorThread: errorThread, completionHandler: completionHandler, refreshIfUnauthenticated: true)
    }

    @discardableResult
    func request(
        _ target: NetworkTarget,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void,
        refreshIfUnauthenticated: Bool
    ) -> CancellableRequest? {
        guard let urlRequest = buildRequestFrom(target)
        else {
            print("\n\n__REQUEST_ target failed due to wrong base url:", target, "\n\n")
            let domain = (userStorage.baseUrl ?? "") + target.commonPath + target.path
            completionHandler(.failure(
                NSError.init(domain: domain, code: ErrorCodes.Network.notValidApi)
            ))
            return nil
        }
        print("\n\n__REQUEST_ Start url:", urlRequest.httpMethod ?? "", urlRequest.url?.absoluteString ?? "nil", "\ntarget:", target, "\nbody:", urlRequest, "\n\n")

        let requestTask = networkSession.loadData(with: urlRequest) { [weak self] data, response, error in
            guard let self else {
                errorThread.async { completionHandler(.failure(AppFailure(type: .default, rawError: error))) }
                return
            }
            guard let httpResponse = response as? HTTPURLResponse,
                  let data // Check valid response
            else {
                if (error as? URLError)?.code == URLError.Code.cancelled || (error as? NSError)?.code == NSURLErrorCancelled {
                    // canceled, do nothing
                    print("\n__REQUEST_ cancelled", String.init(describing: error), "\n\n")
                    errorThread.async { completionHandler(.failure(AppFailure(type: .default, rawError: error))) }
                    return
                }
                let error = error ?? self.buildError(message: "Strings.Request.failed", url: urlRequest.url)
                print("\n__REQUEST_ Main _error:", error, "response:", String(describing: response), "\n\n")
                errorThread.async { completionHandler(.failure(error)) }
                return
            }
            // Check status code
            guard 200..<300 ~= httpResponse.statusCode
            else {
                // handle error code
                let parsed = try? self.decoder.decode(ErrorResponse.self, from: data)
                if refreshIfUnauthenticated, httpResponse.statusCode == 401 || parsed?.message == Headers.Unauthenticated {
                    // retry request
                    self.interceptorQueueResolver.refreshToken { [weak self] result in
                        switch result {
                        case .success:
                            self?.request(target, responseThread: responseThread, errorThread: errorThread, completionHandler: completionHandler, refreshIfUnauthenticated: false)
                            return
                        case .failure(let error):
                            self?.secureStorage.clear()
                            //NotificationCenter.default.post(name: NSNotification.Name.openLogin, object: nil)
                            errorThread.async { completionHandler(.failure(error)) }
                            return
                        }
                    }
                    print("\n__REQUEST_ ErrorBody went to refreshToken parsed:", String(describing: parsed), "_httpResponse:", httpResponse, "\n__data:", String(decoding: data, as: UTF8.self), "\n\n")
                } else {
                    let error: Error!
                    if let value = parsed {
                        error = self.buildError(
                            code: httpResponse.statusCode,
                            message: value.message,
                            url: urlRequest.url
                        )
                    } else {
                        error = self.buildError(
                            code: httpResponse.statusCode,
                            message: "Strings.Request.serializeFailed",
                            url: urlRequest.url
                        )
                    }
                    errorThread.async { completionHandler(.failure(error)) }
                    print("\n__REQUEST_ ErrorBody url:", urlRequest.url?.absoluteString ?? "nil", "\n failed:", String(describing: parsed), "_httpResponse:", httpResponse, "\n__data:", String(decoding: data, as: UTF8.self), "\n\n")
                    return
                }
                errorThread.async { completionHandler(.failure(AppFailure(type: .default, rawError: error))) }
                return
            }
            responseThread.async { completionHandler(.success(())) }
        }

        return requestTask
    }
}

// FormDataRequest
extension NetworkManagerImpl {
    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, data: data, fullFileName: fullFileName, responseThread: .main, errorThread: .main, completionHandler: completionHandler, refreshIfUnauthenticated: true)
    }

    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        responseThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, data: data, fullFileName: fullFileName, responseThread: responseThread, errorThread: .main, completionHandler: completionHandler, refreshIfUnauthenticated: true)
    }

    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void
    ) -> CancellableRequest? {
        return request(target, data: data, fullFileName: fullFileName, responseThread: responseThread, errorThread: errorThread, completionHandler: completionHandler, refreshIfUnauthenticated: true)
    }

    @discardableResult
    func request(
        _ target: NetworkTarget,
        data: Data,
        fullFileName: String,
        responseThread: DispatchQueue,
        errorThread: DispatchQueue,
        completionHandler: @escaping (Result<Void, Error>) -> Void,
        refreshIfUnauthenticated: Bool
    ) -> CancellableRequest? {
        // Define the boundary string for multipart form data
        let boundary = UUID().uuidString
        // Create the multipart form data body
        let fieldData = NSMutableData()
        fieldData.append("--\(boundary)\r\n")
        fieldData.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fullFileName)\"\r\n")
        fieldData.append("Content-Type: image/jpg\r\n")
        fieldData.append("\r\n")
        fieldData.append(data)
        fieldData.append("\r\n")
        // Add the final boundary
        fieldData.append("--\(boundary)--\r\n")
        guard let urlRequest = buildFormDataRequest(target: target, boundary: boundary)
        else {
            print("\n\n__REQUEST_ target failed due to wrong base url:", target, "\n\n")
            let domain = (userStorage.baseUrl ?? "") + target.commonPath + target.path
            completionHandler(.failure(
                NSError.init(domain: domain, code: ErrorCodes.Network.notValidApi)
            ))
            return nil
        }
        print("\n\n__REQUEST_ Start url:", urlRequest.httpMethod ?? "", urlRequest.url?.absoluteString ?? "nil", "\ntarget:", target, "\nbody:", urlRequest, "\n\n")

        let requestTask = networkSession.loadFileData(with: urlRequest, data: fieldData as Data) { [weak self] data, response, error in
            guard let self else { return }
            guard let httpResponse = response as? HTTPURLResponse,
                  let data // Check valid response
            else {
                if (error as? URLError)?.code == URLError.Code.cancelled || (error as? NSError)?.code == NSURLErrorCancelled {
                    // canceled, do nothing
                    print("\n__REQUEST_ cancelled", String.init(describing: error), "\n\n")
                    return
                }
                let error = error ?? self.buildError(message: "Strings.Request.failed", url: urlRequest.url)
                print("\n__REQUEST_ Main _error:", error, "response:", String(describing: response), "\n\n")
                errorThread.async { completionHandler(.failure(error)) }
                return
            }
            // Check status code
            guard 200..<300 ~= httpResponse.statusCode
            else { // handle error code
                let parsed = try? self.decoder.decode(ErrorResponse.self, from: data)
                if refreshIfUnauthenticated, httpResponse.statusCode == 401 || parsed?.message == Headers.Unauthenticated {
                    // retry request
                    self.interceptorQueueResolver.refreshToken { [weak self] result in
                        switch result {
                        case .success:
                            self?.request(target, responseThread: responseThread, errorThread: errorThread, completionHandler: completionHandler, refreshIfUnauthenticated: false)
                            return
                        case .failure(let error):
                            self?.secureStorage.clear()
                            //NotificationCenter.default.post(name: NSNotification.Name.openLogin, object: nil)
                            errorThread.async { completionHandler(.failure(error)) }
                            return
                        }
                    }
                    print("\n__REQUEST_ ErrorBody went to refreshToken parsed:", String(describing: parsed), " _httpResponse:", httpResponse, "\n__data:", String(decoding: data, as: UTF8.self), "\n\n")
                } else {
                    let error: Error!
                    if let value = parsed {
                        error = self.buildError(
                            code: httpResponse.statusCode,
                            message: value.message,
                            url: urlRequest.url
                        )
                    } else {
                        error = self.buildError(
                            code: httpResponse.statusCode,
                            message: "Strings.Request.serializeFailed",
                            url: urlRequest.url
                        )
                    }
                    errorThread.async { completionHandler(.failure(error)) }
                    print("\n__REQUEST_ ErrorBody url:", urlRequest.url?.absoluteString ?? "nil", " \n failed:", String(describing: parsed), "_httpResponse:", httpResponse, "\n__data:", String(decoding: data, as: UTF8.self), "\n\n")
                }
                return
            }
            responseThread.async { completionHandler(.success(())) }
        }
        return requestTask
    }

    private func buildFormDataRequest(target: NetworkTarget, boundary: String) -> URLRequest? {
        // Create the request URL
        guard let url = buildUrlFrom(target) else { return nil }

        // Create the request object
        var request = URLRequest(
            url: url,
            cachePolicy: .reloadIgnoringCacheData,
            timeoutInterval: target.timeout
        )
        request.httpMethod = target.method.rawValue
        // Basic Headers
        let accessToken = secureStorage.accessToken
        request.setValue("Bearer \(accessToken ?? "")", forHTTPHeaderField: Headers.Authorization)
        // Set the Content-Type header with the boundary
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        return request
    }
}

public class SnakeCaseJSONDecoder: JSONDecoder {
    override init() {
        super.init()
        keyDecodingStrategy = .convertFromSnakeCase
    }
}
