import UIKit
import SnapKit

private typealias Module = SettingsScreen

extension Module {
    final class ContentView: BaseView {

        override func resolveSubviews() {
            backgroundColor = .blue
        }
    }
}
