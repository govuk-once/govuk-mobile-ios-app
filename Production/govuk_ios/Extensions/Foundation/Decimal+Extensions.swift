import Foundation

extension Decimal {
    var poundsAndPenceString: String {
        formatted(
            .currency(code: "GBP")
            .locale(Locale(identifier: "en_GB"))
        )
    }
}
