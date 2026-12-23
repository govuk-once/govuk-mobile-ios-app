import Combine

protocol NotificationCentreServiceInterface {
    func fetchNotifications(forceRefresh: Bool, callback: @escaping ((NotificationResult) -> Void))
    func fetchNotification(with id: String,
                           callback: @escaping (SingleNotificationResult) -> Void)
    func cachedNotifications() -> [Notification]

    func markUnread(with id: String)
    func markRead(with id: String)
    func delete(with id: String)
    func clear()

    var notificationsUpdated: AnyPublisher<[Notification], Never> { get }
}

extension NotificationCentreServiceInterface {
    func fetchNotifications(callback: @escaping ((NotificationResult) -> Void)) {
        fetchNotifications(forceRefresh: false, callback: callback)
    }

    func fetchNotificationsInBackground() {
        fetchNotifications(forceRefresh: false, callback: { /* no-op */ _ in })
    }
}

class NotificationCentreService: NotificationCentreServiceInterface {
    let serviceClient: NotificationCentreServiceClientInterface
    let repository: NotificationCentreRepositoryInterface

    private let notificationsUpdatedSubject = PassthroughSubject<[Notification], Never>()
    var notificationsUpdated: AnyPublisher<[Notification], Never> {
        notificationsUpdatedSubject.eraseToAnyPublisher()
    }

    private var fetchTask: Task<Void, Never>?

    init(
        serviceClient: NotificationCentreServiceClientInterface,
        repository: NotificationCentreRepositoryInterface) {
        self.serviceClient = serviceClient
        self.repository = repository
    }

    func fetchNotifications(forceRefresh: Bool, callback: @escaping (NotificationResult) -> Void) {
        let cached = forceRefresh ? [] : repository.fetchAll()

        if cached.isEmpty {
            fetchTask?.cancel()
            fetchTask = Task { [weak self] in
                let result: NotificationResult = await withCheckedContinuation { continuation in
                    guard let self else {
                        continuation.resume(returning: .success([]))
                        return
                    }
                    serviceClient.fetchNotifications { result in
                        continuation.resume(returning: result)
                    }
                }
                if case let .success(notifications) = result, !Task.isCancelled {
                    self?.repository.store(notifications: notifications)
                    self?.notificationsUpdatedSubject.send(notifications)
                }
                callback(result)
            }
        } else {
            callback(.success(cached))
        }
    }

    func fetchNotification(with id: String, callback:
        @escaping (SingleNotificationResult) -> Void) {
        if let cached = repository.fetchNotification(with: id) {
            callback(.success(cached))
        } else {
            return serviceClient.fetchNotification(with: id, callback: callback)
        }
    }

    func markUnread(with id: String) {
        repository.updateNotification(with: id, isUnread: true)
        serviceClient.updateNotification(status: .unread, for: id) {
            /* No-op */
        }
        notificationsUpdatedSubject.send(repository.fetchAll())
    }

    func markRead(with id: String) {
        repository.updateNotification(with: id, isUnread: false)
        serviceClient.updateNotification(status: .read, for: id) {
            /* No-op */
        }
        notificationsUpdatedSubject.send(repository.fetchAll())
    }

    func delete(with id: String) {
        repository.deleteNotification(with: id)
        serviceClient.deleteNotification(with: id) {
            /* No-op */
        }
        notificationsUpdatedSubject.send(repository.fetchAll())
    }

    func cachedNotifications() -> [Notification] {
        repository.fetchAllLastKnown()
    }

    func clear() {
        fetchTask?.cancel()
        fetchTask = nil
        repository.clear()
        notificationsUpdatedSubject.send([])
    }
}
