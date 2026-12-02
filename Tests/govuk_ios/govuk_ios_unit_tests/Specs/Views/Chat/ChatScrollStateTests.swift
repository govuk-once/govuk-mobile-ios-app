import Testing
import SwiftUI

@testable import govuk_ios

@Suite
@MainActor
struct ChatScrollStateTests {
    private let viewportHeight: CGFloat = 600
    private let portraitWidth: CGFloat = 400
    private let landscapeWidth: CGFloat = 800

    /// Records a layout at portrait width, then lays out at landscape width (a rotation)
    /// and returns where the transcript should scroll back to.
    private func restoreAfterRotating(content: CGRect,
                                      cells: [String: CGRect],
                                      cellsAfterRotating: [String: CGRect]? = nil,
                                      requestInFlight: Bool = false) -> ChatScrollState.Restore? {
        let sut = ChatScrollState()
        let recorded = sut.layoutChanged(
            content: content,
            viewportHeight: viewportHeight,
            cells: cells,
            requestInFlight: false
        )
        #expect(recorded == nil)

        var rotatedContent = content
        rotatedContent.size.width = landscapeWidth
        return sut.layoutChanged(
            content: rotatedContent,
            viewportHeight: viewportHeight,
            cells: cellsAfterRotating ?? cells,
            requestInFlight: requestInFlight
        )
    }

    private func content(minY: CGFloat, height: CGFloat = 5000) -> CGRect {
        CGRect(x: 0, y: minY, width: portraitWidth, height: height)
    }

    private func cell(minY: CGFloat, height: CGFloat) -> CGRect {
        CGRect(x: 0, y: minY, width: portraitWidth, height: height)
    }

    // MARK: - At the top

    @Test
    func rotating_atTop_restoresTop() {
        let restore = restoreAfterRotating(
            content: content(minY: 0),
            cells: ["first": cell(minY: 100, height: 500)]
        )

        #expect(restore == .top)
    }

    // MARK: - At the bottom

    @Test
    func rotating_atBottom_restoresBottom() {
        // The bottom of the content is at the bottom of the screen.
        let restore = restoreAfterRotating(
            content: content(minY: -4400),
            cells: ["last": cell(minY: -400, height: 1000)]
        )

        #expect(restore == .bottom)
    }

    @Test
    func rotating_withinToleranceOfBottom_restoresBottom() {
        let restore = restoreAfterRotating(
            content: content(minY: -4400 + ChatScrollState.bottomTolerance),
            cells: ["last": cell(minY: -400, height: 1000)]
        )

        #expect(restore == .bottom)
    }

    @Test
    func rotating_whenTranscriptFitsOnScreen_restoresBottom() {
        let restore = restoreAfterRotating(
            content: content(minY: 0, height: 500),
            cells: ["first": cell(minY: 100, height: 300)]
        )

        #expect(restore == .bottom)
    }

    // MARK: - Part-way down

    @Test
    func rotating_partWayThroughCell_keepsSameFractionOfCellAtTop() {
        // A quarter of the 1000pt cell is above the top of the screen.
        let before = ["answer": cell(minY: -250, height: 1000)]
        // After rotating, the cell is laid out at a different height.
        let after = ["answer": cell(minY: -100, height: 1400)]

        let restore = restoreAfterRotating(
            content: content(minY: -1250),
            cells: before,
            cellsAfterRotating: after
        )

        // 0.25 × 1400 / (1400 − 600) = 0.4375
        #expect(restore == .cell(cellID: "answer", anchor: UnitPoint(x: 0.5, y: 0.4375)))
    }

    @Test
    func rotating_justAboveToleranceOfBottom_keepsCellPosition() {
        let restore = restoreAfterRotating(
            content: content(minY: -4400 + ChatScrollState.bottomTolerance + 1),
            cells: ["last": cell(minY: -250, height: 1000)]
        )

        // 0.25 × 1000 / (1000 − 600) = 0.625
        #expect(restore == .cell(cellID: "last", anchor: UnitPoint(x: 0.5, y: 0.625)))
    }

    @Test
    func rotating_usesTheCellAtTheTopOfTheScreen() {
        let cells = [
            "scrolledOff": cell(minY: -1200, height: 800),
            "atTop": cell(minY: -400, height: 1600),
            "below": cell(minY: 1200, height: 500),
        ]

        let restore = restoreAfterRotating(content: content(minY: -1500), cells: cells)

        // 400 / 1600 = 0.25 through the cell, then 0.25 × 1600 / (1600 − 600) = 0.4
        #expect(restore == .cell(cellID: "atTop", anchor: UnitPoint(x: 0.5, y: 0.4)))
    }

    @Test
    func rotating_whenTopCellIsNoLongerLaidOut_restoresTop() {
        let restore = restoreAfterRotating(
            content: content(minY: -1250),
            cells: ["answer": cell(minY: -250, height: 1000)],
            cellsAfterRotating: [:]
        )

        #expect(restore == .top)
    }

    // MARK: - While an answer is streaming

    @Test
    func rotating_whileRequestInFlight_restoresLatestQuestion() {
        let restore = restoreAfterRotating(
            content: content(minY: -1250),
            cells: ["answer": cell(minY: -250, height: 1000)],
            requestInFlight: true
        )

        #expect(restore == .latestQuestion)
    }

    // MARK: - Recording the position

    @Test
    func layoutChanged_withoutWidthChange_recordsPositionAndDoesNotRestore() {
        let sut = ChatScrollState()
        let cells = ["answer": cell(minY: -250, height: 1000)]

        let first = sut.layoutChanged(content: content(minY: -1250),
                                      viewportHeight: viewportHeight,
                                      cells: cells,
                                      requestInFlight: false)
        let second = sut.layoutChanged(content: content(minY: -1250),
                                       viewportHeight: viewportHeight,
                                       cells: cells,
                                       requestInFlight: false)

        #expect(first == nil)
        #expect(second == nil)
        #expect(sut.layoutWidth == portraitWidth)
        #expect(sut.topCellID == "answer")
        #expect(sut.topCellFraction == 0.25)
        #expect(sut.isAtBottom == false)
    }

    @Test
    func layoutChanged_atTop_recordsNoTopCell() {
        let sut = ChatScrollState()

        _ = sut.layoutChanged(content: content(minY: 0),
                              viewportHeight: viewportHeight,
                              cells: ["first": cell(minY: 100, height: 500)],
                              requestInFlight: false)

        #expect(sut.topCellID == nil)
        #expect(sut.topCellFraction == 0)
    }

    @Test
    func layoutChanged_withZeroHeightTopCell_recordsZeroFraction() {
        let sut = ChatScrollState()

        _ = sut.layoutChanged(content: content(minY: -1000),
                              viewportHeight: viewportHeight,
                              cells: ["empty": CGRect(x: 0, y: 5, width: portraitWidth, height: 0),
                                      "answer": cell(minY: 10, height: 1000)],
                              requestInFlight: false)

        #expect(sut.topCellID == "empty")
        #expect(sut.topCellFraction == 0)
    }

    @Test
    func layoutChanged_afterRotating_recordsAtNewWidth() {
        let sut = ChatScrollState()
        let cells = ["answer": cell(minY: -250, height: 1000)]
        _ = sut.layoutChanged(content: content(minY: -1250),
                              viewportHeight: viewportHeight,
                              cells: cells,
                              requestInFlight: false)

        var rotated = content(minY: -1250)
        rotated.size.width = landscapeWidth
        let restore = sut.layoutChanged(content: rotated,
                                        viewportHeight: viewportHeight,
                                        cells: cells,
                                        requestInFlight: false)
        let next = sut.layoutChanged(content: rotated,
                                     viewportHeight: viewportHeight,
                                     cells: cells,
                                     requestInFlight: false)

        #expect(restore != nil)
        #expect(next == nil)
        #expect(sut.layoutWidth == landscapeWidth)
    }

    // MARK: - anchor(showing:ofCellHeight:viewportHeight:)

    @Test(arguments: [
        (0.0, 1000.0, 0.0),     // The top of the cell
        (0.25, 1000.0, 0.625),  // 0.25 × 1000 / (1000 − 600)
        (0.9, 1000.0, 1.0),     // Beyond what the cell can scroll, so clamped to its bottom
        (1.0, 1000.0, 1.0),
    ] as [(CGFloat, CGFloat, CGFloat)])
    func anchor_tallCell(fraction: CGFloat, height: CGFloat, expectedY: CGFloat) {
        let anchor = ChatScrollState.anchor(showing: fraction,
                                            ofCellHeight: height,
                                            viewportHeight: viewportHeight)

        #expect(anchor == UnitPoint(x: 0.5, y: expectedY))
    }

    @Test(arguments: [300.0, 600.0] as [CGFloat])
    func anchor_cellThatFitsOnScreen_isTop(height: CGFloat) {
        let anchor = ChatScrollState.anchor(showing: 0.5,
                                            ofCellHeight: height,
                                            viewportHeight: viewportHeight)

        #expect(anchor == .top)
    }
}
