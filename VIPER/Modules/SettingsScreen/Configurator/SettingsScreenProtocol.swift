import Foundation
import UIKit

public extension SettingsScreen {
    typealias Configurator = SettingsScreenProtocol
}

public protocol SettingsScreenProtocol: BaseConfigureProtocol {
    func configure(_ configuration: SettingsScreen.Configuration?) -> UIViewController
}
