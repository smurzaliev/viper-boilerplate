import UIKit

open class BaseView: UIView {
    private(set) var didCallLayoutSubviewsOnce: Bool = false

    public convenience init() {
        self.init(frame: .zero)
    }

    override public init(frame: CGRect) {
        super.init(frame: frame)
        resolveSubviews()
    }

    override open func layoutSubviews() {
        super.layoutSubviews()
        guard !didCallLayoutSubviewsOnce else { return }
        didLayoutSubviewsOnce()
        didCallLayoutSubviewsOnce = true
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func resolveSubviews() {}
    open func didLayoutSubviewsOnce() {}
}

open class BaseStackView: UIStackView {
    private(set) var didCallLayoutSubviewsOnce: Bool = false

    public convenience init() {
        self.init(frame: .zero)
    }

    override public init(frame: CGRect) {
        super.init(frame: frame)
        resolveSubviews()
    }

    override open func layoutSubviews() {
        super.layoutSubviews()
        guard !didCallLayoutSubviewsOnce else { return }
        didLayoutSubviewsOnce()
        didCallLayoutSubviewsOnce = true
    }

    @available(*, unavailable)
    public required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func resolveSubviews() {}
    open func didLayoutSubviewsOnce() {}
}

open class BaseLabel: UILabel {
    public convenience init() {
        self.init(frame: .zero)
    }

    override public init(frame: CGRect) {
        super.init(frame: frame)
        resolveSubviews()
    }

    @available(*, unavailable)
    public required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func resolveSubviews() {}
}

open class BaseUIControl: UIControl {
    public convenience init() {
        self.init(frame: .zero)
    }

    override public init(frame: CGRect) {
        super.init(frame: frame)
        resolveSubviews()
    }

    @available(*, unavailable)
    public required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func resolveSubviews() {}
}
