import Foundation
import Factory

private typealias Module = SplashScreen

extension Module {
    final class Presenter: ViewOutput {

        weak var view: ViewInput!
        weak var moduleOutput: ModuleOutput?
        
        var interactor: InteractorInput!
        var router: RouterInput!
        @Injected(\.rootRouter) var rootRouter
        
        private var configData: ConfigData?
        

        func viewDidLoad() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.rootRouter.routeToMain()
            }
        }
    }
}

extension Module.Presenter: Module.ModuleInput {
    func configure(_ data: SplashScreen.ConfigData) {
        self.configData = data
    }
}

extension Module.Presenter: Module.InteractorOutput {
}
