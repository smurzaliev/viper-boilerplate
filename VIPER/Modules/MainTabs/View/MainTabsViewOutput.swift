private typealias Module = MainTabs

public extension Module {
    typealias ViewOutput = MainTabsViewOutput
    
    struct ViewDTO {}
}

public protocol MainTabsViewOutput {
    func viewDidLoad()
}
