import UIKit

protocol WindowProtocol {
    func switchRootViewCtrl(
        _ viewCtrl: UIViewController,
        animated: Bool,
        duration: TimeInterval,
        options: UIView.AnimationOptions,
        completion: (() -> Void)?
    )

    func switchRootViewCtrl(
        _ viewCtrl: UIViewController
    )

    func switchRootViewCtrl(
        _ viewCtrl: UIViewController,
        animated: Bool
    )

    var rootViewController: UIViewController? { get }
}

extension UIWindow: WindowProtocol {
    func switchRootViewCtrl(_ viewCtrl: UIViewController) {
        switchRootViewCtrl(viewCtrl, animated: true)
    }

    func switchRootViewCtrl(
        _ viewCtrl: UIViewController,
        animated: Bool
    ) {
        switchRootViewCtrl(
            viewCtrl,
            animated: animated,
            duration: 0.5,
            options: .transitionCrossDissolve,
            completion: nil
        )
    }

    func switchRootViewCtrl(
        _ viewCtrl: UIViewController,
        animated: Bool,
        duration: TimeInterval,
        options: UIView.AnimationOptions,
        completion: (() -> Void)?
    ) {
        guard animated, rootViewController != nil
        else {
            let initial = rootViewController == nil
            rootViewController = viewCtrl
            if initial {
                makeKeyAndVisible()
            }
            return
        }
        setRootViewCtrl(
            viewCtrl,
            options: TransitionOptions.init(direction: .fade, style: .easeIn),
            { completed in completion?() }
        )
    }
}
