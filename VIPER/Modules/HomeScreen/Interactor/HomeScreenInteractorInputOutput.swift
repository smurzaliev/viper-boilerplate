import Foundation

private typealias Module = HomeScreen

public extension Module {
    typealias InteractorInput = HomeScreenInteractorInput
    typealias InteractorOutput = HomeScreenInteractorOutput
}

public protocol HomeScreenInteractorInput {
}

public protocol HomeScreenInteractorOutput: AnyObject {
}
