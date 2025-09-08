import SnapKit
import UIKit

public class ActivityIndicator: UIView {
    public static let shared = ActivityIndicator()
    public static var spinnerSize: CGFloat = 56.0

    private let backgroundView: UIView = build {
        $0.backgroundColor = .clear
        $0.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
    }

    let spinnerView = UIActivityIndicatorView()

    public init() {
        super.init(frame: .zero)
        configureViews()
    }

    public required init?(coder aDecoder: NSCoder) {
        #if DEBUG
            fatalError("init(coder:) has not been implemented")
        #endif
        return nil
    }

    private func configureViews() {
        addSubview(backgroundView)
        backgroundView.addSubview(spinnerView)

        backgroundView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        spinnerView.snp.makeConstraints {
            $0.centerX.centerY.equalToSuperview()
        }
    }

    public static func show() {
        let indicator = ActivityIndicator.shared
        guard let keyWindow = UIApplication.shared.windows.filter(\.isKeyWindow).first,
              !keyWindow.subviews.contains(indicator) else { return }
        keyWindow.addSubview(indicator)
        indicator.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        indicator.spinnerView.startAnimating()
    }

    public static func hide() {
        guard let keyWindow = UIApplication.shared.windows.filter(\.isKeyWindow).first else { return }
        keyWindow.subviews.forEach {
            if $0 is ActivityIndicator {
                $0.removeFromSuperview()
            }
        }
    }
}
