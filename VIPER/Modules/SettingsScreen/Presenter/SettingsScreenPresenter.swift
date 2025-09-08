private typealias Module = SettingsScreen

extension Module {
    final class Presenter: ViewOutput {

        weak var view: ViewInput!
        weak var moduleOutput: ModuleOutput?
        
        var interactor: InteractorInput!
        var router: RouterInput!
        
        private var configData: ConfigData?
        

        func viewDidLoad() {
        }
    }
}

extension Module.Presenter: Module.ModuleInput {
    func configure(_ data: SettingsScreen.ConfigData) {
        self.configData = data
    }
}

extension Module.Presenter: Module.InteractorOutput {
}
