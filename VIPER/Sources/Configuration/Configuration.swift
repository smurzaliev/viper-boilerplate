import UIKit

public struct Configuration: Decodable {
    public var config: String
    public var baseUrl: String

    public init() {
        self.config = ""
        self.baseUrl = ""
    }
}
