import Foundation

final class MockChatService: ChatServiceInterface {
    var _markChatBannerSeenCalled = false
    func markChatBannerSeen() {
        _markChatBannerSeenCalled = true
    }

    var _stubbedIsEnabled = true
    var isEnabled: Bool {
        _stubbedIsEnabled
    }

    var _stubbedRetryAction: (() -> Void)?
    var retryAction: (() -> Void)? {
        _stubbedRetryAction
    }

    var _stubbedIsRetryAction: Bool = false
    var isRetryAction: Bool {
        _stubbedIsRetryAction
    }

    var _stubbedQuestionResult: ChatQuestionResult?
    var _shouldHoldQuestionCompletetion = false
    var _receivedQuestions: [String] = []
    var _receivedQuestionCompletion: ((ChatQuestionResult) -> Void)?
    func askQuestion(_ question: String,
                     isSuggestedPrompt: Bool?,
                     completion: @escaping (ChatQuestionResult) -> Void) {
        _receivedQuestions.append(question)
        _receivedQuestionCompletion = completion
        guard !_shouldHoldQuestionCompletetion else { return }
        guard let result = _stubbedQuestionResult else {
            return completion(.failure(ChatError.apiUnavailable))
        }
        completion(result)
    }

    var _stubbedAnswerResults: [ChatAnswerResult] = []
    func pollForAnswer(_ pendingQuestion: PendingQuestion,
                       completion: @escaping (ChatAnswerResult) -> Void) {
        guard let result = nextResult() else {
            return completion(.failure(ChatError.apiUnavailable))
        }
        completion(result)
    }

    private func nextResult() -> ChatAnswerResult? {
        guard _stubbedAnswerResults.count > 0 else { return nil }
        return _stubbedAnswerResults.removeFirst()
    }

    var _stubbedHistoryResult: ChatHistoryResult?
    func chatHistory(conversationId: String,
                     completion: @escaping (ChatHistoryResult) -> Void) {
        guard let result = _stubbedHistoryResult else {
            return completion(.failure(ChatError.apiUnavailable))
        }
        completion(result)
    }

    var _receivedSendFeedbackCalls: [(conversationId: String, answerId: String, isPositive: Bool)] = []
    var _stubbedSendFeedbackResult: ChatFeedbackResult = .success(())
    func sendFeedback(conversationId: String,
                      answerId: String,
                      isPositive: Bool,
                      completion: @escaping (ChatFeedbackResult) -> Void) {
        _receivedSendFeedbackCalls.append((conversationId, answerId, isPositive))
        completion(_stubbedSendFeedbackResult)
    }

    var _clearHistoryCalled = false
    func clearHistory() {
        _clearHistoryCalled = true
        _stubbedConversationId = nil
    }

    var _stubbedConversationId: String?
    var currentConversationId: String? {
        _stubbedConversationId
    }

    var _stubbedPrivacyNotice: URL = URL(string: "https://example.com/privacy")!
    var privacyNotice: URL {
        _stubbedPrivacyNotice
    }

    var _stubbedTermsAndConditions: URL = URL(string: "https://example.com/termsAndConditions")!
    var termsAndConditions: URL {
        _stubbedTermsAndConditions
    }

    var _stubbedAbout: URL = URL(string: "https://example.com/about")!
    var about: URL {
        _stubbedAbout
    }

    var _stubbedFeedback: URL = URL(string: "https://example.com/feedback")!
    var feedback: URL {
        _stubbedFeedback
    }
}
