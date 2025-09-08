import UIKit

open class BaseViewController: UIViewController, BaseViewInput {
    public var preferredNavBarTintColor: UIColor {
        return UIColor.blue
    }

    public var shouldHideNavBar = false

    private var observers: [Any] = []

    override public func viewDidLoad() {
        super.viewDidLoad()

        baseSetupUI()
        setupConstraints()

        print("viewDidLoad | \(NSStringFromClass(Self.self)) |")
    }

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        observers.forEach { item in
            NotificationCenter.default.removeObserver(item)
        }
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setupConstraints() {}
    func setupUI() {}

    private func setupNavigationStyle() {
        navigationItem.backButtonTitle = String.init()
        navigationItem.largeTitleDisplayMode = .always

        guard #available(iOS 13.0, *) else { return }
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.black]
//        appearance.largeTitleTextAttributes = [.foregroundColor: preferredNavBarTintColor, .font: Fonts.headerTitle]
//        let whiteBackButton = Assets.ArrowBack.white.image.withInsets(insets: UIEdgeInsets.init(top: 0, left: 8, bottom: 0, right: 0))
//        appearance.setBackIndicatorImage(whiteBackButton, transitionMaskImage: whiteBackButton)

        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
    }

    private func baseSetupUI() {
        defer { setupUI() }
        view.backgroundColor = .white // Colors.Background.general.color
        edgesForExtendedLayout = .top
        setupNavigationStyle()
    }

    override open func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if let nav = navigationController as? BaseNavController,
           let top = nav.topViewController {
            nav.updateNavBar(viewCtrl: top, animated: true)
        } else {
            navigationController?.navigationBar.tintColor = preferredNavBarTintColor
        }
    }

    // MARK: - BaseViewInput

    @MainActor
    open func showProgress(_ show: Bool) {
        DispatchQueue.main.async { [weak self] in
            self?.view.endEditing(true)
            show ? ActivityIndicator.show() : ActivityIndicator.hide()
        }
    }

    @MainActor
    public func hideKeyboard() {
        if Thread.isMainThread {
            view.endEditing(true)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.view.endEditing(true)
            }
        }
    }

    @MainActor
    public func showAlert(title: String, message: String) {
        showAlert(title: title, message: message, actionTitle: "", action: nil, cancellable: true)
    }

    @MainActor
    public func showError(_ error: String) {
        showAlert(title: "", message: error, actionTitle: "", action: nil, cancellable: true)
    }

    @MainActor
    public func showAlert(
        title: String,
        message: String,
        actionTitle: String,
        action callback: (() -> Void)?,
        cancellable: Bool
    ) {
        DispatchQueue.main.async { [weak self] in
            let alert = UIAlertController.init(title: title, message: message, preferredStyle: .alert)
            if !actionTitle.isBlank {
                let action = UIAlertAction.init(title: actionTitle, style: .default, handler: { _ in callback?() })
                alert.addAction(action)
            }
            if cancellable {
                let cancel = UIAlertAction.init(title: "Cancel", style: .default, handler: nil)
                alert.addAction(cancel)
            }
            self?.present(alert, animated: true, completion: nil)
        }
    }

    @MainActor
    public func showErrorForKey(_ key: Int, _ text: String) {
        getErrorDisplayableViewsForKey(key)
            .forEach { $0.showError(text) }
    }

    @MainActor
    public func hideErrorForKey(_ key: Int) {
        getErrorDisplayableViewsForKey(key)
            .forEach { $0.hideError() }
    }

    @MainActor
    private func getErrorDisplayableViewsForKey(_ key: Int) -> [ErrorDisplayable] {
        return view.getAllSubviews()
            .filter { $0.tag == key && $0 is ErrorDisplayable }
            .compactMap { $0 as? ErrorDisplayable }
    }

    open func didReceiveKeyboardEvent(_ params: KeyboardParams) {}

    // MARK: - SafeArea & Window

    var window: UIWindow? {
        return UIApplication.shared.windows.first(where: { $0.isKeyWindow })
    }

    var safeTopInset: CGFloat {
        return window?.safeAreaInsets.top ?? 0
    }

    var safeBottomInset: CGFloat {
        return window?.safeAreaInsets.bottom ?? 0
    }

    var buttonBottomInset: CGFloat {
        return safeBottomInset > 0 ? 0 : 16
    }

    // MARK: - Keyboard

    func setupTapViewHideKeyboard() {
        view.addGestureRecognizer(UITapGestureRecognizer.init(
            target: self,
            action: #selector(tapView)
        ))
    }

    @objc func tapView() {
        hideKeyboard()
    }

    func subscribeAllKeyboardEvents() {
        subscribeKeyboardEvents([
            UIResponder.keyboardWillShowNotification,
            UIResponder.keyboardDidShowNotification,
            UIResponder.keyboardWillHideNotification,
            UIResponder.keyboardDidHideNotification
        ])
    }

    func subscribeKeyboardEvents(_ events: NSNotification.Name...) {
        subscribeKeyboardEvents(events)
    }

    func subscribeKeyboardEvents(_ events: [NSNotification.Name]) {
        let listener: (Notification) -> Void = { [weak self] notification in
            guard let params = self?.mapKeyboardParams(notification: notification)
            else { return }
            self?.didReceiveKeyboardEvent(params)
        }
        events.forEach { name in
            let observer = NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil, using: listener)
            observers.append(observer)
        }
    }

    func mapKeyboardParams(notification: Notification) -> KeyboardParams? {
        guard let info = notification.userInfo,
              let rect = (info[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue,
              let time = info[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
              let curve = info[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt
        else { return nil }
        return KeyboardParams(rect: rect, animationTime: time, animationCurve: curve, state: notification.name)
    }

    // MARK: - Other

    func setupGradient(topColor: UIColor, bottomColor: UIColor) {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame.size = view.frame.size
        gradientLayer.colors = [topColor.cgColor, bottomColor.cgColor]
        view.layer.addSublayer(gradientLayer)
    }
}
