import Foundation

struct ErrorResponse: Decodable {
    let message: String
    let code: String?

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.message = try container.decode(String.self, forKey: .error_message)
        self.code = try container.decodeIfPresent(String.self, forKey: .error_code)
    }

    enum CodingKeys: CodingKey {
        case error_message
        case error_code
    }
}
