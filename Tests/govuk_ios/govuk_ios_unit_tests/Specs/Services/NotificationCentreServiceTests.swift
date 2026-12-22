import Combine
import Foundation
import Testing

@testable import govuk_ios

@Suite(.serialized)
final class NotificationCentreServiceTests {
    var mockNotificationCentreServiceClient: MockNotificationCentreServiceClient!
    var mockNotificationCentreRepository: MockNotificationCentreRepository!
    var SUT: NotificationCentreService!

    init() {
        mockNotificationCentreServiceClient = .init()
        mockNotificationCentreRepository = .init()

        SUT = .init(
            serviceClient: mockNotificationCentreServiceClient,
            repository: mockNotificationCentreRepository)
    }

    // MARK: - Fetch all

    @Test
    func fetchNotifications_hitsRepo_returnsExpectedValue() async throws {
        let cached: [govuk_ios.Notification] = [
            .arrange(id: "1"),
            .arrange(id: "2"),
            .arrange(id: "3")
        ]
        mockNotificationCentreRepository._fetchAllResponse = cached

        let result = await withCheckedContinuation { continuation in
            SUT.fetchNotifications(callback: {
                continuation.resume(returning: $0)
            })
        }

        let response = try #require(try? result.get())
        #expect(response.count == cached.count)
    }

    @Test
    func fetchNotifications_missRepo_hitsClient_returnsExpectedValue() async throws {
        mockNotificationCentreRepository
            ._fetchAllResponse = []

        let fetched: [govuk_ios.Notification] = [.arrange(id: "1"), .arrange(id: "2")]
        mockNotificationCentreServiceClient._fetchNotificationsResult = .success(fetched)

        let result = await withCheckedContinuation { continuation in
            SUT.fetchNotifications(callback: {
                continuation.resume(returning: $0)
            })
        }

        let response = try #require(try? result.get())
        #expect(response.count == fetched.count)
    }

    @Test
    func fetchNotifications_missRepo_hitsClient_returnsError() async throws {
        mockNotificationCentreRepository
            ._fetchAllResponse = []

        mockNotificationCentreServiceClient
            ._fetchNotificationsResult =
            .failure(.apiUnavailable)

        let result = await withCheckedContinuation { continuation in
            SUT.fetchNotifications(callback: {
                continuation.resume(returning: $0)
            })
        }

        let fetchError = try #require(result.getError())
        #expect(fetchError == .apiUnavailable)
    }

    // MARK: - Fetch single

    @Test
    func fetchSingleNotification_hitsRepo_returnsExpectedValue() async throws {
        mockNotificationCentreRepository._fetchNotificationResponse =
            .arrange(id: "1", body: "Body 1", status: "UNREAD")

        let result = await withCheckedContinuation { continuation in
            SUT.fetchNotification(with: "1", callback: {
                continuation.resume(returning: $0)
            })
        }

        let response = try #require(try? result.get())
        #expect(response.id == "1")
        #expect(response.body == "Body 1")
        // Have deliberately excluded the rest of the properties as they're long strings
        // and would make the assertions messy
        #expect(response.status == "UNREAD")
    }

    @Test
    func fetchSingleNotification_missRepo_hitsClient_returnsExpectedValue() async throws {
        mockNotificationCentreRepository
            ._fetchNotificationResponse = nil

        mockNotificationCentreServiceClient._fetchNotificationResult =
            .success(.arrange(id: "2", title: "Test 2"))


        let result = await withCheckedContinuation { continuation in
            SUT.fetchNotification(with: "2", callback: {
                continuation.resume(returning: $0)
            })
        }

        let response = try #require(try? result.get())
        #expect(response.id == "2")
        #expect(response.title == "Test 2")
    }

    @Test
    func fetchSingleNotification_missRepo_hitsClient_returnsError() async throws {
        mockNotificationCentreRepository
            ._fetchNotificationResponse = nil

        mockNotificationCentreServiceClient
            ._fetchNotificationResult =
            .failure(.apiUnavailable)

        let result = await withCheckedContinuation { continuation in
            SUT.fetchNotification(with: "1", callback: {
                continuation.resume(returning: $0)
            })
        }

        let fetchError = try #require(result.getError())
        #expect(fetchError == .apiUnavailable)
    }

    // MARK: - Mark read
    @Test
    func markNotificationRead_updatesRepo_makesApiCall() async throws {
        SUT.markRead(with: "1")

        #expect(mockNotificationCentreRepository._didUpdateNotificationId == "1")
        #expect(mockNotificationCentreRepository._didUpdateNotificationUnread == false)

        #expect(mockNotificationCentreServiceClient._didUpdateNotificationID == "1")
        #expect(mockNotificationCentreServiceClient._didUpdateNotificationStatus == .read)
    }

    // MARK: - Mark unread

    @Test
    func markNotificationUnRead_updatesRepo_makesApiCall() async throws {
        SUT.markUnread(with: "2")

        #expect(mockNotificationCentreRepository._didUpdateNotificationId == "2")
        #expect(mockNotificationCentreRepository._didUpdateNotificationUnread == true)

        #expect(mockNotificationCentreServiceClient._didUpdateNotificationID == "2")
        #expect(mockNotificationCentreServiceClient._didUpdateNotificationStatus == .unread)
    }

    // MARK: - Delete

    @Test
    func deleteNotification_updatesRepo_makesApiCall() async throws {
        SUT.delete(with: "3")

        #expect(mockNotificationCentreRepository._didDeleteNotificationId == "3")

        #expect(mockNotificationCentreServiceClient._didDeleteNotificationId == "3")
    }

    // MARK: - Force refresh

    @Test
    func fetchNotifications_forceRefresh_bypassesCache_makesApiCall() async throws {
        mockNotificationCentreRepository._fetchAllResponse = [.arrange(id: "1")]
        let fetched: [govuk_ios.Notification] = [.arrange(id: "2")]
        mockNotificationCentreServiceClient._fetchNotificationsResult = .success(fetched)

        let result = await withCheckedContinuation { continuation in
            SUT.fetchNotifications(forceRefresh: true) {
                continuation.resume(returning: $0)
            }
        }

        let response = try #require(try? result.get())
        #expect(response.count == fetched.count)
    }

    // MARK: - Publisher

    @Test
    func fetchNotifications_success_callsPublisher() async throws {
        let fetched: [govuk_ios.Notification] = [.arrange(id: "1"), .arrange(id: "2")]
        mockNotificationCentreRepository._fetchAllResponse = []
        mockNotificationCentreServiceClient._fetchNotificationsResult = .success(fetched)

        var receivedNotifications: [govuk_ios.Notification]?
        let cancellable = SUT.notificationsUpdated.sink { receivedNotifications = $0 }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            SUT.fetchNotifications(forceRefresh: false) { _ in continuation.resume() }
        }

        #expect(receivedNotifications?.count == fetched.count)
        _ = cancellable
    }

    @Test
    func markRead_callsPublisher() {
        mockNotificationCentreRepository._fetchAllResponse = [.arrange(id: "1")]

        var receivedNotifications: [govuk_ios.Notification]?
        let cancellable = SUT.notificationsUpdated.sink { receivedNotifications = $0 }

        SUT.markRead(with: "1")

        #expect(receivedNotifications != nil)
        _ = cancellable
    }

    @Test
    func markUnread_callsPublisher() {
        mockNotificationCentreRepository._fetchAllResponse = [.arrange(id: "1")]

        var receivedNotifications: [govuk_ios.Notification]?
        let cancellable = SUT.notificationsUpdated.sink { receivedNotifications = $0 }

        SUT.markUnread(with: "1")

        #expect(receivedNotifications != nil)
        _ = cancellable
    }

    @Test
    func delete_firesPublisher() {
        mockNotificationCentreRepository._fetchAllResponse = [.arrange(id: "1")]

        var receivedNotifications: [govuk_ios.Notification]?
        let cancellable = SUT.notificationsUpdated.sink { receivedNotifications = $0 }

        SUT.delete(with: "1")

        #expect(receivedNotifications != nil)
        _ = cancellable
    }

    @Test
    func clear_firesPublisher_withEmptyArray() {
        var receivedNotifications: [govuk_ios.Notification]?
        let cancellable = SUT.notificationsUpdated.sink { receivedNotifications = $0 }

        SUT.clear()

        #expect(receivedNotifications?.isEmpty == true)
        _ = cancellable
    }

    // MARK: - Cached notifications

    @Test
    func cachedNotifications_delegatesToFetchAllLastKnown() {
        let notifications: [govuk_ios.Notification] = [.arrange(id: "1"), .arrange(id: "2")]
        mockNotificationCentreRepository._fetchAllLastKnownResponse = notifications

        let result = SUT.cachedNotifications()

        #expect(result.count == notifications.count)
    }

    // MARK: - Clear

    @Test
    func clear_callsRepositoryClear() {
        SUT.clear()

        #expect(mockNotificationCentreRepository._clearCallCount == 1)
    }

    @Test
    func fetchNotifications_clearedWhileFetching_doesNotStoreOrPublish() async {
        mockNotificationCentreServiceClient._holdFetchNotificationsCallback = true
        var published: [[govuk_ios.Notification]] = []
        let cancellable = SUT.notificationsUpdated.sink { published.append($0) }

        async let result: NotificationResult = withCheckedContinuation { continuation in
            SUT.fetchNotifications(forceRefresh: true) { continuation.resume(returning: $0) }
        }
        await mockNotificationCentreServiceClient.waitForHeldCallback()
        SUT.clear()
        mockNotificationCentreServiceClient._heldFetchNotificationsCallback?(.success([.arrange(id: "1")]))

        _ = await result

        #expect(mockNotificationCentreRepository._storedNotifications == nil)
        #expect(published.count == 1)
        #expect(published.first?.isEmpty == true)
        _ = cancellable
    }

    @Test
    func fetchNotifications_startedAfterClear_storesAndPublishes() async {
        mockNotificationCentreServiceClient._holdFetchNotificationsCallback = true
        var published: [[govuk_ios.Notification]] = []
        let cancellable = SUT.notificationsUpdated.sink { published.append($0) }

        SUT.clear()
        async let result: NotificationResult = withCheckedContinuation { continuation in
            SUT.fetchNotifications(forceRefresh: true) { continuation.resume(returning: $0) }
        }
        await mockNotificationCentreServiceClient.waitForHeldCallback()
        mockNotificationCentreServiceClient._heldFetchNotificationsCallback?(.success([.arrange(id: "1")]))

        _ = await result

        #expect(mockNotificationCentreRepository._storedNotifications?.count == 1)
        #expect(published.last?.count == 1)
        _ = cancellable
    }
}
