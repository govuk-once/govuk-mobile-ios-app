import SwiftUI
import GovKit
import GovKitUI
import Lottie


struct ChatView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @StateObject private var viewModel: ChatViewModel
    private let voiceOverFocusService: VoiceOverFocusServiceInterface
    @AccessibilityFocusState private(set) var textAreaAccessibilityFocused: Bool
    @Namespace var topID
    @Namespace var bottomID
    @FocusState private var textAreaFocused: Bool
    @State private var textAreaFocusedAnimationTrigger = true
    @State var showClearChatAlert: Bool = false
    @State private var backgroundOpacity = 0.25
    @State private var scrollState = ChatScrollState()
    private let introDuration = 0.5
    private let transitionDuration = 0.3
    @State private var showAnimation = true
    @State private var showText = false
    @State private var headerHasStarted = false
    private var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("UI_TESTING")
    }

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
    
    private var headerAnimationTitleView: some View {
        ZStack {
            LottieView(animation: .named(viewModel.animation(
                for: colorScheme)))
            .animationSpeed(1.5)
            .playing(loopMode: .playOnce)
            .animationDidFinish { finished in
                guard finished else { return }
                withAnimation(.easeOut(duration: 0.5)) {
                    showAnimation = false
                }
                withAnimation(.easeIn(duration: 0.5)) {
                    showText = true
                }
            }
            .frame(height: 60)
            .aspectRatio(contentMode: .fit)
            .opacity(isUITesting ? 0 : showAnimation ? 1 : 0)
            
            Text(.Chat.chatHeader)
                .font(.govUK.title2Bold)
                .foregroundStyle(Color(UIColor.govUK.text.primary))
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .opacity(isUITesting ? 1: showText ? 1 : 0)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 60)
        .accessibilityAddTraits(.isHeader)
        .offset(y: -8.0)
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
                    .frame(height: 0)
                    .id(topID)
                headerAnimationTitleView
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
              let viewportHeight = layout.viewportHeight,
              let restore = scrollState.layoutChanged(
                content: content,
                viewportHeight: viewportHeight,
                cells: layout.cells,
                requestInFlight: viewModel.requestInFlight
              ) else { return }
        DispatchQueue.main.async {
            switch restore {
            case .latestQuestion:
                proxy.scrollTo(viewModel.latestQuestionID, anchor: .top)
            case .top:
                proxy.scrollTo(topID, anchor: .top)
            case .bottom:
                proxy.scrollTo(bottomID, anchor: .bottom)
            case let .cell(cellID, anchor):
                proxy.scrollTo(cellID, anchor: anchor)
            }
        }
    }

    @ViewBuilder
    private var chatExampleQuestionsView: some View {
        let showExampleQuestions = viewModel.showExampleQuestions &&
        textAreaFocusedAnimationTrigger
        if showExampleQuestions {
            VStack(spacing: 16) {
                ChatExampleQuestionsView(
                    viewModel: viewModel.chatExampleQuestionsViewModel,
                    askQuestion: askQuestion
                )
                ChatPrivacyNoticeView(
                    text: viewModel.introPrivacyText,
                    openPrivacyNotice: viewModel.openPrivacyNoticeLink
                )
            }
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
