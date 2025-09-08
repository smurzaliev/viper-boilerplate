import UIKit

extension UIView {
    var cornerRadius: CGFloat {
        get { layer.cornerRadius }
        set {
            layer.masksToBounds = true
            layer.cornerRadius = abs(CGFloat(Int(newValue * 100)) / 100)
        }
    }

    func parentView<T: UIView>(of type: T.Type) -> T? {
        guard let view = superview
        else { return nil }
        return (view as? T) ?? view.parentView(of: T.self)
    }

    func setCornerRadius(radius: CGFloat) {
        layer.cornerRadius = radius
        layer.masksToBounds = true
    }

    func addSubviews(_ views: [UIView]) {
        views.forEach { eachView in
            self.addSubview(eachView)
        }
    }

    func addSubviews(_ views: UIView...) {
        addSubviews(views)
    }

    class func getAllSubviews<T: UIView>(from parenView: UIView) -> [T] {
        return parenView.subviews.flatMap { subView -> [T] in
            var result = getAllSubviews(from: subView) as [T]
            if let view = subView as? T { result.append(view) }
            return result
        }
    }

    class func getAllSubviews(from parenView: UIView, types: [UIView.Type]) -> [UIView] {
        return parenView.subviews.flatMap { subView -> [UIView] in
            var result = getAllSubviews(from: subView) as [UIView]
            for type in types {
                if subView.classForCoder == type {
                    result.append(subView)
                    return result
                }
            }
            return result
        }
    }

    func getAllSubviews<T: UIView>() -> [T] {
        return UIView.getAllSubviews(from: self) as [T]
    }

    func get(all types: [UIView.Type]) -> [UIView] {
        return UIView.getAllSubviews(from: self, types: types)
    }

    func findChild<T: UIView>() -> T? {
        guard !subviews.isEmpty
        else { return self as? T }
        for view in subviews {
            if let view: T = view.findChild() { return view }
        }
        return nil
    }

    // passes animation to completionblock
    static func animateCompletionInclusive(
        withDuration duration: TimeInterval = 0.3,
        delay: TimeInterval = 0,
        options: UIView.AnimationOptions = [],
        animations: @escaping () -> Void
    ) {
        animate(
            withDuration: duration,
            delay: delay,
            options: options,
            animations: animations,
            completion: { _ in animations() }
        )
    }
}
