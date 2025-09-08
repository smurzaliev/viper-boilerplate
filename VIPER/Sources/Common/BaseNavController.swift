import UIKit

open class BaseNavController: UINavigationController {
    public var preferredNavigationBarTintColor: UIColor = .blue
    public var prefersLargeTitles: Bool = true

    init() {
        super.init(nibName: nil, bundle: nil)
        baseSetupUI()
    }

    override init(rootViewController: UIViewController) {
        super.init(rootViewController: rootViewController)
        baseSetupUI()
    }

    override init(navigationBarClass: AnyClass?, toolbarClass: AnyClass?) {
        super.init(navigationBarClass: navigationBarClass, toolbarClass: toolbarClass)
        baseSetupUI()
    }

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        baseSetupUI()
    }

    private func baseSetupUI() {
        defer { setupUI() }
        delegate = self
    }

    open func setupUI() {}

    @available(*, unavailable)
    public required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override open var preferredStatusBarStyle: UIStatusBarStyle {
        return .default
    }

    override open var childForStatusBarStyle: UIViewController? {
        return viewControllers.last
    }

    public func updateNavBar(
        viewCtrl: UIViewController,
        animated: Bool
    ) {
        let viewCtrl = viewCtrl as? BaseViewController
        let tintColor = viewCtrl?.preferredNavBarTintColor ?? preferredNavigationBarTintColor
        let hideBar = viewCtrl?.shouldHideNavBar ?? false
        navigationBar.tintColor = tintColor

        if navigationBar.prefersLargeTitles != prefersLargeTitles {
            navigationBar.prefersLargeTitles = prefersLargeTitles
        }
        if isNavigationBarHidden != hideBar {
            setNavigationBarHidden(hideBar, animated: animated)
        }
    }
}

extension BaseNavController: UINavigationControllerDelegate {
    public func navigationController(
        _ navigationController: UINavigationController,
        willShow viewController: UIViewController,
        animated: Bool
    ) {
        updateNavBar(viewCtrl: viewController, animated: animated)
    }

    public func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool
    ) {
        updateNavBar(viewCtrl: viewController, animated: animated)
    }
}
