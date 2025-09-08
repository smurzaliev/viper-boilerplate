public protocol BaseViewInput: AnyObject {
    func showProgress(_ show: Bool)
    func hideKeyboard()
    func showError(_ error: String)
    func showAlert(title: String, message: String, actionTitle: String, action: (() -> Void)?, cancellable: Bool)
}
