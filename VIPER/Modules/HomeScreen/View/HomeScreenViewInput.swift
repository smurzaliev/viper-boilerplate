private typealias Module = HomeScreen

public extension Module {
    typealias ViewInput = HomeScreenViewInput
    
    struct ViewModel {}
}

public protocol HomeScreenViewInput: BaseViewInput {
}
