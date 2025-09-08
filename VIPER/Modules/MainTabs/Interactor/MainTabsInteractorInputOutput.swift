import Foundation

private typealias Module = MainTabs

public extension Module {
    typealias InteractorInput = MainTabsInteractorInput
    typealias InteractorOutput = MainTabsInteractorOutput
}

public protocol MainTabsInteractorInput {
}

public protocol MainTabsInteractorOutput: AnyObject {
}
