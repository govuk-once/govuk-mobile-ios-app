import Foundation
import GovKit

protocol ChatServiceInterface {
    // MARK: - Service
    func askQuestion(_ question: String,
                     isSuggestedPrompt: Bool?,
                     completion: @escaping (ChatQuestionResult) -> Void)
    func pollForAnswer(_ pendingQuestion: PendingQuestion,
                       completion: @escaping (ChatAnswerResult) -> Void)
    func chatHistory(conversationId: String,
                     completion: @escaping (ChatHistoryResult) -> Void)
    func sendFeedback(conversationId: String,
                      answerId: String,
                      isPositive: Bool,
                      completion: @escaping (ChatFeedbackResult) -> Void)
    func clearHistory()
    func markChatBannerSeen()

    // MARK: - Configuration
    var currentConversationId: String? { get }
    var isEnabled: Bool { get }
    var privacyNotice: URL { get }
    var termsAndConditions: URL { get }
    var about: URL { get }
    var feedback: URL { get }
}

// MARK: - Service
final class ChatService: ChatServiceInterface {
    private let serviceClient: ChatServiceClientInterface
    private let chatRepository: ChatRepositoryInterface
    private let configService: AppConfigServiceInterface
    private let userDefaultsService: UserDefaultsServiceInterface

    var currentConversationId: String? {
        chatRepository.fetchConversation()
    }

    init(serviceClient: ChatServiceClientInterface,
         chatRepository: ChatRepositoryInterface,
         configService: AppConfigServiceInterface,
         userDefaultsService: UserDefaultsServiceInterface) {
        self.serviceClient = serviceClient
        self.chatRepository = chatRepository
        self.configService = configService
        self.userDefaultsService = userDefaultsService
        // Chat onboarding has been removed: delete the flag it left on devices.
        userDefaultsService.removeObject(forKey: .legacyChatOnboardingSeen)
    }

    func askQuestion(_ question: String,
                     isSuggestedPrompt: Bool?,
                     completion: @escaping (ChatQuestionResult) -> Void) {
        serviceClient.askQuestion(
            question,
            isSuggestedPrompt: isSuggestedPrompt,
            conversationId: currentConversationId,
            completion: { [weak self] result in
                switch result {
                case .success(let pendingQuestion):
                    self?.setConversationId(pendingQuestion.conversationId)
                    completion(.success(pendingQuestion))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        )
    }

    func pollForAnswer(_ pendingQuestion: PendingQuestion,
                       completion: @escaping (ChatAnswerResult) -> Void) {
        serviceClient.fetchAnswer(
            conversationId: pendingQuestion.conversationId,
            questionId: pendingQuestion.id,
            completion: { [weak self] result in
                guard let self else {
                    return
                }
                switch result {
                case .success(let answer):
                    guard answer.answerAvailable else {
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + (self.pollingInterval)
                        ) {
                            self.pollForAnswer(
                                pendingQuestion,
                                completion: completion
                            )
                        }
                        return
                    }
                    completion(.success(answer))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        )
    }

    func chatHistory(conversationId: String,
                     completion: @escaping (ChatHistoryResult) -> Void) {
        setConversationId(conversationId)
        serviceClient.fetchHistory(
            conversationId: conversationId,
            completion: { result in
                switch result {
                case .success(let history):
                    completion(.success(history))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        )
    }

    func sendFeedback(conversationId: String,
                      answerId: String,
                      isPositive: Bool,
                      completion: @escaping (ChatFeedbackResult) -> Void) {
        serviceClient.sendFeedback(
            conversationId: conversationId,
            answerId: answerId,
            isPositive: isPositive,
            completion: { result in
                switch result {
                case .success, .failure(.feedbackAlreadyGiven):
                    completion(.success(()))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        )
    }

    func clearHistory() {
        setConversationId(nil)
    }

    func markChatBannerSeen() {
        guard let chatBanner = configService.chatBanner else { return }
        userDefaultsService.markSeen(banner: chatBanner)
    }

    private func setConversationId(_ conversationId: String?) {
        guard conversationId != currentConversationId else { return }
        chatRepository.saveConversation(conversationId)
    }
}

// MARK: - Configuration
extension ChatService {
    private var pollingInterval: TimeInterval {
        configService.chatPollIntervalSeconds
    }

    var isEnabled: Bool {
        configService.isFeatureEnabled(key: .chat)
    }

    var privacyNotice: URL {
        configService.chatUrls?.privacyNotice ?? Constants.API.defaultChatPrivacyNoticeUrl
    }

    var termsAndConditions: URL {
        configService.chatUrls?.termsAndConditions ?? Constants.API.defaultChatTermsUrl
    }

    var about: URL {
        configService.chatUrls?.about ?? Constants.API.defaultChatAboutUrl
    }

    var feedback: URL {
        configService.chatUrls?.feedback ?? Constants.API.defaultChatFeedbackUrl
    }
}
