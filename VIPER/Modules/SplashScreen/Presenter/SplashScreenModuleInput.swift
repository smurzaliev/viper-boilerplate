public struct SplashScreen {
    public typealias Configuration = (ModuleInput) -> ModuleOutput?

    public typealias ModuleInput = SplashScreenModuleInput
    public typealias ModuleOutput = SplashScreenModuleOutput
}

public extension SplashScreen {
    struct ConfigData {}
}

public protocol SplashScreenModuleInput: AnyObject {
    func configure(_ data: SplashScreen.ConfigData)
}

public protocol SplashScreenModuleOutput: AnyObject {
}
