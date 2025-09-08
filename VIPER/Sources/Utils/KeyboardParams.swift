import Foundation
import UIKit

public struct KeyboardParams {
    let rect: CGRect
    let animationTime: TimeInterval
    let animationCurve: UInt
    let state: NSNotification.Name

    var show: Bool {
        return state == UIResponder.keyboardDidShowNotification || state == UIResponder.keyboardWillShowNotification
    }

    var animationCurveEnum: UIView.AnimationCurve? {
        return UIView.AnimationCurve.init(rawValue: Int(animationCurve))
    }

    var animationOption: UIView.AnimationOptions {
        switch animationCurveEnum {
        case .easeIn: return .curveEaseIn
        case .easeInOut: return .curveEaseInOut
        case .easeOut: return .curveEaseOut
        case .linear: return .curveLinear
        default: return .curveLinear
        }
    }
}
