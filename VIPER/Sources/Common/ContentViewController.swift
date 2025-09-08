import Foundation
import UIKit

open class ContentViewController<View: UIView>: BaseViewController {
    public private(set) var contentView = View()

    init(contentView: View) {
        self.contentView = contentView
        super.init()
    }

    override init() {
        super.init()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override public func viewDidLoad() {
        super.viewDidLoad()

        view.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}
