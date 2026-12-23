import Foundation
import Testing

@testable import govuk_ios

@Suite
@MainActor
class NotificationCentreRepositoryTests {
    class MockDateProvider: NotificationCentreRepository.DateProvider {
        var _mockDate: Date = Date()

        override var currentDate: Date {
            _mockDate
        }
    }

    let mockDateProvider: MockDateProvider!
    let SUT: NotificationCentreRepositoryInterface!

    var dateForTest = Date()

    init() {
        mockDateProvider = .init()
        SUT = NotificationCentreRepository(dateProvider: mockDateProvider)
    }

    @Test
    func store_retrievesCorrectly() {
        let testObjs: [govuk_ios.Notification] = [.arrange(id: "1"), .arrange(id: "2")]

        SUT.store(notifications: testObjs)

        let stored = SUT.fetchAll()

        #expect(stored == testObjs)
    }

    @Test
    func retrieve_onceExpired_fails() {
        let testObjs: [govuk_ios.Notification] = [.arrange(id: "1")]

        // Set it back 10 minutes
        mockDateProvider._mockDate = dateForTest.addingTimeInterval(-600)

        SUT.store(notifications: testObjs)

        // Move it back to now
        mockDateProvider._mockDate = Date()

        let stored = SUT.fetchAll()

        #expect(stored.isEmpty)
    }

    @Test
    func retrieve_single_returnsExpectedValue() throws {
        let testObjs: [govuk_ios.Notification] = [
            .arrange(id: "1"),
            .arrange(id: "3", body: "Body 3 read", status: "READ")
        ]

        SUT.store(notifications: testObjs)

        let stored = try #require(SUT.fetchNotification(with: "3"))

        #expect(stored.id == "3")
        #expect(stored.body == "Body 3 read")
    }

    @Test
    func retrieve_single_withInvalidID_returnsNil() {
        let testObjs: [govuk_ios.Notification] = [.arrange(id: "1")]

        SUT.store(notifications: testObjs)

        let stored = SUT.fetchNotification(with: "invalid")

        #expect(stored == nil)
    }

    @Test
    func delete_updatesAll() {
        let testObjs: [govuk_ios.Notification] = [
            .arrange(id: "1"),
            .arrange(id: "2"),
            .arrange(id: "4")
        ]

        SUT.store(notifications: testObjs)

        SUT.deleteNotification(with: "4")

        let stored = SUT.fetchAll()

        #expect(stored.count == testObjs.count - 1)

        let deleted = stored.first(where: { $0.id == "4" })
        #expect(deleted == nil)
    }

    @Test
    func update_setsFlagCorrectly() throws {
        let testObjs: [govuk_ios.Notification] = [.arrange(id: "5", status: "READ")]

        SUT.store(notifications: testObjs)

        SUT.updateNotification(with: "5", isUnread: true)

        let stored = try #require(SUT.fetchNotification(with: "5"))

        #expect(stored.isUnread)
    }

    @Test
    func fetchAllLastKnown_neverStored_returnsEmpty() {
        let result = SUT.fetchAllLastKnown()

        #expect(result.isEmpty)
    }

    @Test
    func fetchAllLastKnown_afterExpiry_stillReturnsData() {
        let testObjs: [govuk_ios.Notification] = [.arrange(id: "1"), .arrange(id: "2")]

        mockDateProvider._mockDate = dateForTest.addingTimeInterval(-600)
        SUT.store(notifications: testObjs)

        mockDateProvider._mockDate = Date()

        let result = SUT.fetchAllLastKnown()

        #expect(result.count == testObjs.count)
    }

    @Test
    func clear_removesStoredNotifications() {
        SUT.store(notifications: [.arrange(id: "1")])

        SUT.clear()

        #expect(SUT.fetchAllLastKnown().isEmpty)
    }

    // MARK: - isCacheExpired

    @Test
    func isCacheExpired_neverStored_returnsFalse() {
        #expect(SUT.isCacheExpired() == false)
    }

    @Test
    func isCacheExpired_notExpired_returnsFalse() {
        SUT.store(notifications: [.arrange(id: "1")])

        #expect(SUT.isCacheExpired() == false)
    }

    @Test
    func isCacheExpired_expired_returnsTrue() {
        mockDateProvider._mockDate = dateForTest.addingTimeInterval(-600)
        SUT.store(notifications: [.arrange(id: "1")])

        mockDateProvider._mockDate = Date()

        #expect(SUT.isCacheExpired() == true)
    }
}
