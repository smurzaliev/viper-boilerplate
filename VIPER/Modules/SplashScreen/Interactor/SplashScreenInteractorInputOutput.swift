import Foundation

private typealias Module = SplashScreen

public extension Module {
    typealias InteractorInput = SplashScreenInteractorInput
    typealias InteractorOutput = SplashScreenInteractorOutput
}

public protocol SplashScreenInteractorInput {
}

public protocol SplashScreenInteractorOutput: AnyObject {
}
