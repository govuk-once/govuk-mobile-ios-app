import SwiftUI
import GovKit
import GovKitUI


struct ChatView: View {
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @StateObject private var viewModel: ChatViewModel
    private let voiceOverFocusService: VoiceOverFocusServiceInterface
    @AccessibilityFocusState private(set) var textAreaAccessibilityFocused: Bool
    @Namespace var bottomID
    @FocusState private var textAreaFocused: Bool
    @State private var textAreaFocusedAnimationTrigger = true
    @State var showClearChatAlert: Bool = false
    @State private var backgroundOpacity = 0.25
    @State private var scrollPosition = ChatScrollPosition()
    private let introDuration = 0.5
    private let transitionDuration = 0.3

    init(viewModel: ChatViewModel,
         voiceOverFocusService: VoiceOverFocusServiceInterface) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.voiceOverFocusService = voiceOverFocusService
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(UIColor.govUK.fills.surfaceChatBackground)
                    .edgesIgnoringSafeArea(.all)
                    .opacity(backgroundOpacity)
                    .ignoresSafeArea(edges: [.top, .leading, .trailing])

                chatContainerView(geometry.size.height - 32)
                    .conditionalAnimation(.easeInOut(duration: transitionDuration),
                                          value: viewModel.textViewHeight)
            }
        }
        .overlay(content: {
            VStack {
                ProgressView()
                    .accessibilityLabel(.Chat.historyLoadingAccessibilityLabel)
            }
            .opacity(progressOpacity)
            .animation(.easeOut,
                       value: progressOpacity)
            .ignoresSafeArea()
        })
        .onAppear {
            viewModel.loadHistory()
            viewModel.trackScreen(screen: self)
            withAnimation(
                .easeIn(
                    duration: skipIntroFade ? 0.0 : introDuration * 4
                )
            ) {
                backgroundOpacity = 1.0
            }
        }
        .task {
            guard voiceOverEnabled else { return }
            await voiceOverFocusService.focusHeader(labelled: String(localized: .Chat.chatHeader))
        }
        .onDisappear {
            backgroundOpacity = 0.25
        }
        .onTapGesture {
            textAreaFocused = false
        }
        .onChange(of: viewModel.requestInFlight) { requestInFlight in
            if requestInFlight && !viewModel.showProgressView {
                textAreaAccessibilityFocused = true
            }
        }
        .alert(
            viewModel.validationAlertDetails.title,
            isPresented: $viewModel.showValidationAlert,
            presenting: viewModel.validationAlertDetails
        ) { details in
            Button(role: .cancel) {
                textAreaFocused = true
                viewModel.showValidationAlert = false
            } label: {
                Text(details.primaryButtonTitle)
            }
        } message: { details in
            Text(details.message)
        }
    }

    private var skipIntroFade: Bool {
        viewModel.currentConversationExists || voiceOverEnabled
    }

    private var progressOpacity: CGFloat {
        viewModel.showProgressView ? 1.0 : 0.0
    }

    private func chatContainerView(_ frameHeight: CGFloat) -> some View {
        let chatActionView = ChatActionView(
            viewModel: viewModel,
            askQuestion: askQuestion,
            textAreaFocused: $textAreaFocused,
            showClearChatAlert: $showClearChatAlert,
            textAreaFocusedAnimationTrigger: $textAreaFocusedAnimationTrigger,
            maxTextEditorFrameHeight: frameHeight
        )

        return VStack(spacing: 0) {
            chatCellsScrollViewReaderView
                .frame(maxHeight: .infinity)
                .layoutPriority(1)
                .padding(.vertical, 8)
            chatActionView
                .accessibilityFocused($textAreaAccessibilityFocused)
        }
    }

    private var chatCellsView: some View {
        ForEach(viewModel.cellModels, id: \.id) { cellModel in
            HStack {
                if !cellModel.isAnswer {
                    Spacer(minLength: cellModel.questionWidth)
                }
                ChatCellView(viewModel: cellModel)
            }
            .background(ChatScrollLayout.reader { .init(cells: [cellModel.id: $0]) })
        }
    }

    private var chatCellsScrollViewReaderView: some View {
        ScrollViewReader { proxy in
            chatCellsScrollView(proxy: proxy)
        }
        .padding(.horizontal)
    }

    private func chatCellsScrollView(proxy: ScrollViewProxy) -> some View {
        ScrollView {
            VStack {
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 16)
                Text(.Chat.chatHeader)
                    .font(.govUK.title2Bold)
                    .foregroundStyle(Color(UIColor.govUK.text.primary))
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 4.0)
                chatCellsView
                chatExampleQuestionsView
                Text("")
                    .id(bottomID)
            }
            .background(ChatScrollLayout.reader { .init(content: $0) })
        }
        .scrollIndicators(.hidden)
        .background(ChatScrollLayout.reader { .init(viewportHeight: $0.height) })
        .coordinateSpace(name: ChatScrollLayout.coordinateSpace)
        .onPreferenceChange(ChatScrollLayoutKey.self) { layout in
            scrollLayoutChanged(layout, proxy: proxy)
        }
        .onChange(of: viewModel.scrollToBottom) { shouldScroll in
            if shouldScroll {
                withAnimation {
                    proxy.scrollTo(bottomID, anchor: .bottom)
                }
                viewModel.scrollToBottom = false
            }
        }
        .onChange(of: viewModel.scrollToTop) { shouldScroll in
            if shouldScroll {
                withAnimation {
                    proxy.scrollTo(viewModel.latestQuestionID, anchor: .top)
                }
            }
            viewModel.scrollToTop = false
        }
    }

    private func scrollLayoutChanged(_ layout: ChatScrollLayout, proxy: ScrollViewProxy) {
        guard let content = layout.content,
              let viewportHeight = layout.viewportHeight else { return }
        let position = scrollPosition

        if let previousWidth = position.layoutWidth, previousWidth != content.width {
            position.layoutWidth = content.width
            // Work out the scroll from this layout, at the new width, and capture it now:
            // layouts before the scroll below would record the wrong position.
            let target = position.target
            let anchor = target.topCellID
                .flatMap { layout.cells[$0] }
                .map { Self.anchor(showing: target.topCellFraction,
                                   ofCellHeight: $0.height,
                                   viewportHeight: viewportHeight) } ?? .top
            DispatchQueue.main.async {
                restoreScrollPosition(target, anchor: anchor, proxy: proxy)
            }
            return
        }

        position.layoutWidth = content.width
        position.isAtBottom = content.maxY <= viewportHeight + 4
        let topCell = content.minY >= 0 ? nil : layout.cells
            .filter { $0.value.maxY > 0 }
            .min { $0.value.minY < $1.value.minY }
        position.topCellID = topCell?.key
        position.topCellFraction = topCell.map { cell in
            cell.value.height > 0 ? min(max(-cell.value.minY / cell.value.height, 0), 1) : 0
        } ?? 0
    }

    private func restoreScrollPosition(_ target: ChatScrollPosition.Target,
                                       anchor: UnitPoint,
                                       proxy: ScrollViewProxy) {
        if viewModel.requestInFlight {
            proxy.scrollTo(viewModel.latestQuestionID, anchor: .top)
        } else if target.isAtBottom {
            proxy.scrollTo(bottomID, anchor: .bottom)
        } else if let topCellID = target.topCellID {
            proxy.scrollTo(topCellID, anchor: anchor)
        }
    }

    static func anchor(showing fraction: CGFloat,
                       ofCellHeight height: CGFloat,
                       viewportHeight: CGFloat) -> UnitPoint {
        guard height > viewportHeight else { return .top }
        let y = fraction * height / (height - viewportHeight)
        return UnitPoint(x: 0.5, y: min(max(y, 0), 1))
    }

    @ViewBuilder
    private var chatExampleQuestionsView: some View {
        let showExampleQuestions = viewModel.showExampleQuestions &&
        textAreaFocusedAnimationTrigger
        if showExampleQuestions {
            ChatExampleQuestionsView(
                viewModel: viewModel.chatExampleQuestionsViewModel,
                askQuestion: askQuestion
            )
            .transition(.opacity)
            .padding(.top, 4)
            .animation(.easeInOut(duration: 0.2), value: viewModel.showExampleQuestions)
        }
    }

    private func askQuestion(_ questionRequest: AskQuestionRequest) {
        viewModel.askQuestion(questionRequest) { success in
            textAreaFocused = !success
        }
    }
}


private final class ChatScrollPosition {
    struct Target {
        let isAtBottom: Bool
        let topCellID: String?
        let topCellFraction: CGFloat
    }

    var layoutWidth: CGFloat?
    var isAtBottom = true
    /// The first cell showing at the top of the screen, or nil when scrolled to the very top.
    var topCellID: String?
    /// How far through that cell the top of the screen is, from 0 to 1.
    var topCellFraction: CGFloat = 0

    var target: Target {
        Target(isAtBottom: isAtBottom, topCellID: topCellID, topCellFraction: topCellFraction)
    }
}

private struct ChatScrollLayout: Equatable {
    static let coordinateSpace = "chatScrollView"

    var content: CGRect?
    var viewportHeight: CGFloat?
    var cells: [String: CGRect] = [:]

    static func reader(_ layout: @escaping (CGRect) -> ChatScrollLayout) -> some View {
        GeometryReader { geometry in
            Color.clear.preference(
                key: ChatScrollLayoutKey.self,
                value: layout(geometry.frame(in: .named(coordinateSpace)))
            )
        }
    }
}

private struct ChatScrollLayoutKey: PreferenceKey {
    static let defaultValue = ChatScrollLayout()

    static func reduce(value: inout ChatScrollLayout, nextValue: () -> ChatScrollLayout) {
        let next = nextValue()
        value.content = next.content ?? value.content
        value.viewportHeight = next.viewportHeight ?? value.viewportHeight
        value.cells.merge(next.cells) { $1 }
    }
}

extension ChatView: TrackableScreen {
    var trackingName: String {
        "Chat Screen"
    }

    var trackingTitle: String? {
        "Chat Screen"
    }
}
