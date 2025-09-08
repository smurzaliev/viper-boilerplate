import Factory
import Foundation
import UIKit

final class RootRouterImpl: RootRouter {
    private let window: WindowProtocol?

//    @LazyInjected(\.loginScreen) private var loginScreen
    @LazyInjected(\.mainTabsScreen) private var mainTabsScreen
    private let application: UIApplication!

    init(
        window: WindowProtocol?,
        application: UIApplication
    ) {
        self.window = window
        self.application = application
    }

    // MARK: - In app main screens routing

    func routeToLogin() {
//        let viewCtrl = loginScreen.configure()
//        let navigation = UINavigationController(rootViewController: viewCtrl)
//        window?.switchRootViewCtrl(navigation)
    }

    func routeToMain() {
        let viewCtrl = mainTabsScreen.configure()
        window?.switchRootViewCtrl(viewCtrl)
    }

    // MARK: - UIApplication routing

    func canOpenURL(_ url: URL) -> Bool {
        return application.canOpenURL(url)
    }

    func open(_ url: URL) {
        open(url, options: [:], completionHandler: nil)
    }

    func open(_ url: URL, completionHandler completion: ((Bool) -> Void)?) {
        open(url, options: [:], completionHandler: completion)
    }

    func open(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any]) {
        open(url, options: options, completionHandler: nil)
    }

    // Options are specified in the section below for openURL options. An empty options dictionary will result in the same
    // behavior as the older openURL call, aside from the fact that this is asynchronous and calls the completion handler rather
    // than returning a result.
    // The completion handler is called on the main queue.
    func open(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any] = [:], completionHandler completion: ((Bool) -> Void)? = nil) {
        return application.open(url, options: options, completionHandler: completion)
    }

    @available(iOS 15.0, *)
    func open(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any] = [:]) async -> Bool {
        return await application.open(url, options: options)
    }
}
