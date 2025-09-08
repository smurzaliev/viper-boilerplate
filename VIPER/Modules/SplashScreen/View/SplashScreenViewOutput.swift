private typealias Module = SplashScreen

public extension Module {
    typealias ViewOutput = SplashScreenViewOutput
    
    struct ViewDTO {}
}

public protocol SplashScreenViewOutput {
    func viewDidLoad()
}
