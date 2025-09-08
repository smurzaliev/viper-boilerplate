import UIKit
import SnapKit

private typealias Module = HomeScreen

extension Module {
    final class ViewController: ContentViewController<HomeScreen.ContentView>, ViewInput {

        var output: ViewOutput!
        
        override init() {
            super.init()
            shouldHideNavBar = false
        }
        
        required public init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        //MARK: - Views


        // MARK: - Life cycle
        override func viewDidLoad() {
            super.viewDidLoad()
            output.viewDidLoad()
        }
    
        override func setupConstraints() {
        }
        
        override func setupUI() {
        }

        // MARK: - ViewInput
        
    }
}
