import UIKit

private typealias Module = MainTabs

extension Module {
    final class ConfiguratorImpl: Module.Configurator {
        func configure() -> UIViewController { configure(nil) }
        func configure(_ configuration: MainTabs.Configuration?) -> UIViewController {
            let viewCtrl = Module.ViewController()
            
            let router = Module.Router()
            router.viewCtrl = viewCtrl
            
            let presenter = Module.Presenter()
            presenter.view = viewCtrl
            presenter.router = router
            
            let interactor = Module.Interactor()
            interactor.output = presenter
            
            presenter.interactor = interactor
            viewCtrl.output = presenter
            
            presenter.moduleOutput = configuration?(presenter)
            
            return viewCtrl
        }
    }
}
