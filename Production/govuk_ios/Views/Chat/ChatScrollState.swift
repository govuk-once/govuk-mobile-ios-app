import SwiftUI

final class ChatScrollState {
    enum Restore: Equatable {
        case latestQuestion
        case top
        case bottom
        case cell(cellID: String, anchor: UnitPoint)
    }

    static let bottomTolerance: CGFloat = 4

    private(set) var layoutWidth: CGFloat?
    private(set) var isAtBottom = true
    private(set) var topCellID: String?
    private(set) var topCellFraction: CGFloat = 0

    func layoutChanged(content: CGRect,
                       viewportHeight: CGFloat,
                       cells: [String: CGRect],
                       requestInFlight: Bool) -> Restore? {
        if let previousWidth = layoutWidth, previousWidth != content.width {
            layoutWidth = content.width
            return restore(cells: cells,
                           viewportHeight: viewportHeight,
                           requestInFlight: requestInFlight)
        }

        layoutWidth = content.width
        isAtBottom = content.maxY <= viewportHeight + Self.bottomTolerance
        let topCell = content.minY >= 0 ? nil : cells
            .filter { $0.value.maxY > 0 }
            .min { $0.value.minY < $1.value.minY }
        topCellID = topCell?.key
        topCellFraction = topCell.map { cell in
            cell.value.height > 0 ? min(max(-cell.value.minY / cell.value.height, 0), 1) : 0
        } ?? 0
        return nil
    }

    private func restore(cells: [String: CGRect],
                         viewportHeight: CGFloat,
                         requestInFlight: Bool) -> Restore {
        if requestInFlight {
            return .latestQuestion
        }
        if isAtBottom {
            return .bottom
        }
        guard let topCellID, let cell = cells[topCellID] else {
            return .top
        }
        let anchor = Self.anchor(showing: topCellFraction,
                                 ofCellHeight: cell.height,
                                 viewportHeight: viewportHeight)
        return .cell(cellID: topCellID, anchor: anchor)
    }

    static func anchor(showing fraction: CGFloat,
                       ofCellHeight height: CGFloat,
                       viewportHeight: CGFloat) -> UnitPoint {
        guard height > viewportHeight else { return .top }
        let verticalAnchor = fraction * height / (height - viewportHeight)
        return UnitPoint(x: 0.5, y: min(max(verticalAnchor, 0), 1))
    }
}
