import Factory
import UIKit
import SnapKit

private typealias Module = MainTabs

extension Module {
    final class ViewController: UITabBarController, ViewInput {
        @LazyInjected(\.homeTabScreen) private var homeTabScreen
        @LazyInjected(\.settingsTabScreen) private var settingsTabScreen
        var output: ViewOutput!

        // MARK: - Life cycle
        override func viewDidLoad() {
            super.viewDidLoad()
            viewControllers = [
                homeTabScreen.configure(),
                settingsTabScreen.configure()
            ]
            setupUI()
        }
        
        private func setupUI() {
            tabBar.backgroundColor = .white
            tabBar.layer.borderColor = Colors.black.color.cgColor
            tabBar.layer.borderWidth = 1
        }

        // MARK: - ViewInput
        func showProgress(_ show: Bool) {}
        func hideKeyboard() {}
        func showError(_ error: String) {}
        func showAlert(title: String, message: String, actionTitle: String, action: (() -> Void)?, cancellable: Bool) {}
    }
}
