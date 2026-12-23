import SwiftUI
import GovKit

struct HomeContentView: View {
    @StateObject var viewModel: HomeViewModel
    @Namespace var topID
    @State private var seenWidgetIDs: Set<String> = []

    private let scrollViewCoordinateSpace = "scroll"

    init(viewModel: HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { proxy in
                ScrollView {
                    EmptyView()
                        .id(topID)

                    widgetsView

                    let bottomView = ScrollBottomIndicatorView(
                        scrollViewHeight: geometry.size.height,
                        scrollViewCoordinateSpace: scrollViewCoordinateSpace
                    )
                    if #available(iOS 18.0, *) {
                        bottomView
                            .onScrollVisibilityChange { visible in
                                trackIfFirstSeen(
                                    "crown",
                                    isVisible: visible,
                                    type: .crown
                                )
                        }
                    } else {
                        bottomView
                    }
                }
                .onChange(of: viewModel.homeContentScrollToTop) { shouldScroll in
                    if shouldScroll {
                        withAnimation {
                            proxy.scrollTo(topID, anchor: .top)
                        }
                        viewModel.homeContentScrollToTop = false
                    }
                }
                .coordinateSpace(name: scrollViewCoordinateSpace)
            }.onAppear {
                viewModel.updateWidgets()
            }
            .background(Color(uiColor: UIColor.govUK.fills.surfaceBackground))
        }
    }

    var widgetsView: some View {
        VStack(spacing: 34) {
            ForEach(viewModel.widgets, id: \.scrollTrackingIdentifier) { widget in
                if #available(iOS 18.0, *) {
                    widget
                        .onScrollVisibilityChange(threshold: 0.2) { visible in
                            trackIfFirstSeen(
                                widget.scrollTrackingIdentifier,
                                isVisible: visible,
                                type: .header
                            )
                        }
                } else {
                    widget
                }
            }
        }
        .padding(.top, 24)
        .padding(.horizontal, 16)
        .padding(.bottom, 28)
    }

    private func trackIfFirstSeen(
        _ id: String,
        isVisible: Bool,
        type: WidgetType
    ) {
        guard isVisible, seenWidgetIDs.insert(id).inserted else { return }
        viewModel.trackWidgetVisible(text: id, type: type)
    }
}
