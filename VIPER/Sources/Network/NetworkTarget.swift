import Factory
import Foundation

public protocol NetworkTarget {
    var baseURL: String { get }
    var commonPath: String { get }
    var path: String { get }

    var method: NetworkMethod { get }
    var timeout: TimeInterval { get }
    var params: [String: Any]? { get }
    var additionalHeaders: [String: String]? { get }
}

public enum NetworkMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

public extension NetworkTarget {
    /// if need to use other than common base url
    var baseURL: String {
        return Container.shared.configs().getUrl(.baseApi) ?? ""
    }

    /// path after base url, if exist
    var commonPath: String { return "" }
    /// url of request after commonPath
    var path: String { return "" }

    var timeout: TimeInterval { return 120 }

//    var encoding: ParameterEncoding {
//        switch self.method {
//        case .post, .patch, .put:
//            return JSONEncoding.default
//        default:
//           return URLEncoding.default
//        }
//    }
}

public protocol NetworkTargetWithNil {
    var baseURL: String { get }
    var commonPath: String { get }
    var path: String { get }

    var method: NetworkMethod { get }
    var timeout: TimeInterval { get }
    var params: [String: Any?]? { get }
    var additionalHeaders: [String: String]? { get }
}

public extension NetworkTargetWithNil {
    /// if need to use other than common base url
    var baseURL: String {
        return Container.shared.configs().getUrl(.baseApi) ?? ""
    }

    /// path after base url, if exist
    var commonPath: String { return "" }
    /// url of request after commonPath
    var path: String { return "" }

    var timeout: TimeInterval { return 120 }

//    var encoding: ParameterEncoding {
//        switch self.method {
//        case .post, .patch, .put:
//            return JSONEncoding.default
//        default:
//           return URLEncoding.default
//        }
//    }
}
