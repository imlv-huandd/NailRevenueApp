import Foundation

extension Double {
    /// Formats as Vietnamese currency, e.g. 1234567 -> "1.234.567 đ"
    var currencyFormatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        formatter.decimalSeparator = ","
        formatter.maximumFractionDigits = 0
        let number = formatter.string(from: NSNumber(value: self)) ?? String(format: "%.0f", self)
        return "\(number) đ"
    }
}
