import SwiftUI

/// Remembers where the chat transcript is scrolled to, and works out where to scroll back to
/// when the layout width changes (for example on rotation).
///
/// It's a class so that `ChatView` can hold it in `@State` and update it on every layout
/// without causing the view to update again.
final class ChatScrollState {
    enum Restore: Equatable {
        /// An answer is streaming: show the question being answered.
        case latestQuestion
        /// The user was at the very top of the transcript.
        case top
        /// The user was at the bottom of the transcript.
        case bottom
        /// The user was part-way through the transcript: show the same part of this cell
        /// at the top of the screen.
        case cell(cellID: String, anchor: UnitPoint)
    }

    /// How close to the bottom, in points, still counts as being at the bottom.
    static let bottomTolerance: CGFloat = 4

    private(set) var layoutWidth: CGFloat?
    private(set) var isAtBottom = true
    /// The first cell showing at the top of the screen, or nil when scrolled to the very top.
    private(set) var topCellID: String?
    /// How far through that cell the top of the screen is, from 0 to 1.
    private(set) var topCellFraction: CGFloat = 0

    /// Call on every layout of the transcript. Frames are in the scroll view's coordinate space.
    ///
    /// - Returns: Where to scroll to when the width has changed since the last layout.
    ///   Otherwise it records the current scroll position and returns nil.
    func layoutChanged(content: CGRect,
                       viewportHeight: CGFloat,
                       cells: [String: CGRect],
                       requestInFlight: Bool) -> Restore? {
        if let previousWidth = layoutWidth, previousWidth != content.width {
            layoutWidth = content.width
            // Work out the scroll from this layout, at the new width, and don't record it:
            // layouts before the restoring scroll would record the wrong position.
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

    /// The `scrollTo` anchor that puts `fraction` of the way through a cell at the top of
    /// the screen. An anchor lines up the point that far down the cell with the point that
    /// far down the viewport, so the cell's top ends up `y × (height − viewportHeight)`
    /// above the screen.
    static func anchor(showing fraction: CGFloat,
                       ofCellHeight height: CGFloat,
                       viewportHeight: CGFloat) -> UnitPoint {
        guard height > viewportHeight else { return .top }
        let verticalAnchor = fraction * height / (height - viewportHeight)
        return UnitPoint(x: 0.5, y: min(max(verticalAnchor, 0), 1))
    }
}
