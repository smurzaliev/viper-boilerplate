public struct HomeScreen {
    public typealias Configuration = (ModuleInput) -> ModuleOutput?

    public typealias ModuleInput = HomeScreenModuleInput
    public typealias ModuleOutput = HomeScreenModuleOutput
}

public extension HomeScreen {
    struct ConfigData {}
}

public protocol HomeScreenModuleInput: AnyObject {
    func configure(_ data: HomeScreen.ConfigData)
}

public protocol HomeScreenModuleOutput: AnyObject {
}
