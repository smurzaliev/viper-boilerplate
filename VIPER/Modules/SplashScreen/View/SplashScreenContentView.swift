import UIKit
import SnapKit

private typealias Module = SplashScreen

extension Module {
    final class ContentView: BaseView {

        var tempTitle: UILabel = build {
            $0.text = Strings.title
            $0.textColor = Colors.black.color
            $0.lineBreakMode = .byWordWrapping
            $0.numberOfLines = 0
            $0.font = .systemFont(ofSize: 50)
        }
        
        var tempImageView: UIImageView = build {
            $0.image = Assets.tempIcon.image
        }
        
        override func resolveSubviews() {
            backgroundColor = .red
            addSubviews([tempTitle])
            
            tempTitle.snp.makeConstraints {
                $0.centerX.equalToSuperview()
                $0.centerY.equalToSuperview()
            }
        }
    }
}
