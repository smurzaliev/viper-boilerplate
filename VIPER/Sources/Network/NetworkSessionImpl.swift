import Foundation

class NetworkSessionImpl: NetworkSession {
    private let urlSession: URLSession!

    init(
        urlSession: URLSession
    ) {
        self.urlSession = urlSession
    }

    @discardableResult
    func loadData(
        with urlRequest: URLRequest,
        completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void
    ) -> URLSessionDataTaskProtocol {
        let task = urlSession.dataTask(with: urlRequest, completionHandler: completionHandler)
        task.resume()
        return task
    }

    @discardableResult
    func loadFileData(
        with urlRequest: URLRequest,
        data: Data,
        completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void
    ) -> URLSessionDataTaskProtocol {
        let task = urlSession.uploadTask(with: urlRequest, from: data, completionHandler: completionHandler)
        task.resume()
        return task
    }
}

extension URLSessionDataTask: URLSessionDataTaskProtocol {}
