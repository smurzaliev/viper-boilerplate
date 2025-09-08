import UIKit
import SnapKit

private typealias Module = HomeScreen

extension Module {
    final class ContentView: BaseView {

        override func resolveSubviews() {
            backgroundColor = .red
        }
    }
}
