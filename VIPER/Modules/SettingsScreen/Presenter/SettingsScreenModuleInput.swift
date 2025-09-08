public struct SettingsScreen {
    public typealias Configuration = (ModuleInput) -> ModuleOutput?

    public typealias ModuleInput = SettingsScreenModuleInput
    public typealias ModuleOutput = SettingsScreenModuleOutput
}

public extension SettingsScreen {
    struct ConfigData {}
}

public protocol SettingsScreenModuleInput: AnyObject {
    func configure(_ data: SettingsScreen.ConfigData)
}

public protocol SettingsScreenModuleOutput: AnyObject {
}
