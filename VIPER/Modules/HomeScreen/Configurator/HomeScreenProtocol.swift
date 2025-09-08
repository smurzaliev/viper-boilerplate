import Foundation
import UIKit

public extension HomeScreen {
    typealias Configurator = HomeScreenProtocol
}

public protocol HomeScreenProtocol: BaseConfigureProtocol {
    func configure(_ configuration: HomeScreen.Configuration?) -> UIViewController
}
