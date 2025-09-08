import Foundation
import UIKit

public extension MainTabs {
    typealias Configurator = MainTabsProtocol
}

public protocol MainTabsProtocol: BaseConfigureProtocol {
    func configure(_ configuration: MainTabs.Configuration?) -> UIViewController
}
