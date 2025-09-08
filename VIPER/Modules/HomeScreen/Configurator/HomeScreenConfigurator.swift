import UIKit

private typealias Module = HomeScreen

extension Module {
    final class ConfiguratorImpl: Module.Configurator {
        func configure() -> UIViewController { configure(nil) }
        func configure(_ configuration: HomeScreen.Configuration?) -> UIViewController {
            let viewCtrl = Module.ViewController()
            viewCtrl.tabBarItem = UITabBarItem(
                title: "Home",
                image: Assets.tempIcon.image,
                tag: 0
            )
            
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
