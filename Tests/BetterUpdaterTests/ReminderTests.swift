import Foundation
import Testing
@testable import BetterUpdater

@Suite struct ReminderTests {
    private let start = Date(timeIntervalSince1970: 1_750_000_000)

    @Test func choices() {
        #expect(GitHubUpdater.ReminderDelay.allCases.map(\.rawValue) == [3600, 86400, 259200])
    }

    @Test(arguments: GitHubUpdater.ReminderDelay.allCases)
    func expiresAtSelectedDeadline(_ delay: GitHubUpdater.ReminderDelay) {
        let seconds = TimeInterval(delay.rawValue)
        func present(_ elapsed: TimeInterval) -> Bool {
            GitHubUpdater.shouldAutoPresentUpdateWindow(
                forVersion: "2", lastAutoShownVersion: "2", lastAutoShownAt: start,
                now: start.addingTimeInterval(elapsed), snoozeInterval: seconds
            )
        }
        #expect(!present(seconds - 1))
        #expect(present(seconds))
    }

    @Test func advancesDailyCheckOnlyUntilReminderIsConsumed() {
        let deadline = start.addingTimeInterval(3600)
        func next(_ last: Date, limit: Date? = nil) -> Date {
            GitHubUpdater.nextCheckDate(
                interval: 86400, lastCheckDate: last, lastFailureDate: nil,
                reminderAt: deadline, retryNotBefore: limit, now: last
            )
        }
        #expect(next(start) == deadline)
        #expect(next(deadline) == deadline.addingTimeInterval(86400))
        #expect(next(deadline.addingTimeInterval(-5)) == deadline.addingTimeInterval(55))
        let reset = deadline.addingTimeInterval(600)
        #expect(next(start, limit: reset) == reset)
    }
}
