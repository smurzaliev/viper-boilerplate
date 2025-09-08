import Factory

private typealias Module = HomeScreen

extension Module {
    final class Interactor: InteractorInput {
        weak var output: InteractorOutput!

        @LazyInjected(\.networkManager) private var networkManager
        
        
    }
}


