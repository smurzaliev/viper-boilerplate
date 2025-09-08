import Foundation

private typealias Module = SettingsScreen

public extension Module {
    typealias InteractorInput = SettingsScreenInteractorInput
    typealias InteractorOutput = SettingsScreenInteractorOutput
}

public protocol SettingsScreenInteractorInput {
}

public protocol SettingsScreenInteractorOutput: AnyObject {
}
