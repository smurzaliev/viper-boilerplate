private typealias Module = SettingsScreen

public extension Module {
    typealias ViewOutput = SettingsScreenViewOutput
    
    struct ViewDTO {}
}

public protocol SettingsScreenViewOutput {
    func viewDidLoad()
}
