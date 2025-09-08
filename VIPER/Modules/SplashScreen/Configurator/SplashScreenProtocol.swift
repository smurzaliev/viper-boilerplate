import Foundation
import UIKit

public extension SplashScreen {
    typealias Configurator = SplashScreenProtocol
}

public protocol SplashScreenProtocol: BaseConfigureProtocol {
    func configure(_ configuration: SplashScreen.Configuration?) -> UIViewController
}
