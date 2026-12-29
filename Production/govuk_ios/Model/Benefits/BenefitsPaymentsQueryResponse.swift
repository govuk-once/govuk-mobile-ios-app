import Foundation

struct BenefitsPaymentsQueryResponse: Decodable {
    let payments: [Payment]

    init(payments: [Payment]) {
        self.payments = payments
    }

    init(from decoder: Decoder) throws {
        payments = try [Payment](from: decoder)
    }

    struct Payment: Equatable {
        let benefitShortName: String
        let benefitName: String
        let amount: Decimal
        let status: String
        let dueDate: String
        let translatedDueDate: String

        var isPending: Bool {
            status == "PEN"
        }
    }
}

extension BenefitsPaymentsQueryResponse.Payment: Decodable {
    enum CodingKeys: String, CodingKey {
        case benefitShortName
        case benefitName
        case amount
        case status
        case dueDate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        benefitShortName = try container.decode(String.self, forKey: .benefitShortName)
        benefitName = try container.decode(String.self, forKey: .benefitName)
        status = try container.decode(String.self, forKey: .status)
        dueDate = try container.decode(String.self, forKey: .dueDate)
        translatedDueDate = DWPDateFormatter.displayDate(fromISODate: dueDate)
        let amountString = try container.decode(String.self, forKey: .amount)
        guard let amount = Decimal(
            string: amountString,
            locale: Locale(identifier: "en_US_POSIX")
        ) else {
            throw DecodingError.dataCorruptedError(
                forKey: .amount,
                in: container,
                debugDescription: "Invalid amount: \(amountString)"
            )
        }
        self.amount = amount
    }
}
