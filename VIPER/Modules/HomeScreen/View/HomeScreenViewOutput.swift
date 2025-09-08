private typealias Module = HomeScreen

public extension Module {
    typealias ViewOutput = HomeScreenViewOutput
    
    struct ViewDTO {}
}

public protocol HomeScreenViewOutput {
    func viewDidLoad()
}
