import Factory

private typealias Module = SettingsScreen

extension Module {
    final class Interactor: InteractorInput {
        weak var output: InteractorOutput!

        @LazyInjected(\.networkManager) private var networkManager
        
        
    }
}


