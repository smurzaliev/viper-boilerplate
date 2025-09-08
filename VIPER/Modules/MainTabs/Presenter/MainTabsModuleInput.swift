public struct MainTabs {
    public typealias Configuration = (ModuleInput) -> ModuleOutput?

    public typealias ModuleInput = MainTabsModuleInput
    public typealias ModuleOutput = MainTabsModuleOutput
}

public extension MainTabs {
    struct ConfigData {}
}

public protocol MainTabsModuleInput: AnyObject {
    func configure(_ data: MainTabs.ConfigData)
}

public protocol MainTabsModuleOutput: AnyObject {
}
