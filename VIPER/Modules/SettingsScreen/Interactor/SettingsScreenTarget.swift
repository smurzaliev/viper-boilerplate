import Foundation
import Factory

private typealias Module = SettingsScreen

extension Module {
    enum Target {
    }
}

extension Module.Target: NetworkTarget {
    
    var baseURL: String { /// if need to use other than common base url
        return Container.shared.configs().getUrl(.baseApi) ?? ""
    }
    /// path after base url, if exist
    var commonPath: String? { return nil }
    /// url of request after commonPath
    var path: String { return "" }
    
    var method: NetworkMethod { return .get }
    var timeout: TimeInterval { return 120 }
    
    var params: [String: Any]? { return nil }
    
    var additionalHeaders: [String: String]? { return nil }
}
