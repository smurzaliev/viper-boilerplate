private typealias Module = SettingsScreen

public extension Module {
    typealias ViewInput = SettingsScreenViewInput
    
    struct ViewModel {}
}

public protocol SettingsScreenViewInput: BaseViewInput {
}
