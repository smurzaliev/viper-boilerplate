import Foundation
import UIKit

extension CGFloat {
    var toRadians: CGFloat {
        return self * CGFloat.pi / 180
    }
}

extension String {
    static let commaSeparator = ", "
    static let newLine = "\n"

    var isBlank: Bool {
        return trimmingCharacters(in: CharacterSet.whitespaces).isEmpty
    }

    var digits: String {
        return components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
    }

    func convertDateString() -> String? {
        return convert(dateString: self, fromDateFormat: "yyyy-MM-dd hh:mm:ss Z", toDateFormat: "dd MMM yyyy")
    }

    func convert(dateString: String, fromDateFormat: String, toDateFormat: String) -> String? {
        let fromDateFormatter = DateFormatter()
        fromDateFormatter.locale = Locale(identifier: "en_US_POSIX")
        fromDateFormatter.dateFormat = fromDateFormat
        if let fromDateObject = fromDateFormatter.date(from: dateString) {
            let toDateFormatter = DateFormatter()
            toDateFormatter.dateFormat = toDateFormat
            let newDateString = toDateFormatter.string(from: fromDateObject)
            return newDateString
        }
        return nil
    }
}

extension Int {
    var nsNumber: NSNumber {
        return NSNumber(value: self)
    }

    func priceFormatted() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSize = 3
        return formatter.string(from: nsNumber) ?? String.init(self)
    }

    /*
     10000.asString(style: .positional)  // 2:46:40
     10000.asString(style: .abbreviated) // 2h 46m 40s
     10000.asString(style: .short)       // 2 hr, 46 min, 40 sec
     10000.asString(style: .full)        // 2 hours, 46 minutes, 40 seconds
     10000.asString(style: .spellOut)    // two hours, forty-six minutes, forty seconds
     10000.asString(style: .brief)       // 2hr 46min 40sec
      */
    func asString(style: DateComponentsFormatter.UnitsStyle) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second, .nanosecond]
        formatter.unitsStyle = style
        return formatter.string(from: Double(self)) ?? ""
    }
}
