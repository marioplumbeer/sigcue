import XCTest
@testable import sigcue

@MainActor
final class FocusCountdownSoundAlertTests: XCTestCase {

    func testSoundAlertFiresWhenUrgencyIsRed() {
        let mockSound = MockAlertSound()
        let calendarService = SoundAlertMockCalendarService(events: [
            MeetingEvent(
                id: "ongoing",
                title: "Test",
                startDate: Date().addingTimeInterval(-10 * 60),
                endDate: Date().addingTimeInterval(4 * 60),
                calendar: "Work"
            )
        ])
        let service = FocusCountdownService(calendarService: calendarService, alertSound: mockSound)

        service.start()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        service.stop()

        XCTAssertGreaterThanOrEqual(mockSound.playCount, 1)
    }

    func testSoundAlertDoesNotFireWhenUrgencyIsGreen() {
        let mockSound = MockAlertSound()
        let calendarService = SoundAlertMockCalendarService(events: [
            MeetingEvent(
                id: "far-away",
                title: "Test",
                startDate: Date().addingTimeInterval(20 * 60),
                endDate: Date().addingTimeInterval(50 * 60),
                calendar: "Work"
            )
        ])
        let service = FocusCountdownService(calendarService: calendarService, alertSound: mockSound)

        service.start()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        service.stop()

        XCTAssertEqual(mockSound.playCount, 0)
    }

    func testSoundAlertDoesNotRepeatWithinSameSecond() {
        let mockSound = MockAlertSound()
        let calendarService = SoundAlertMockCalendarService(events: [
            MeetingEvent(
                id: "ongoing",
                title: "Test",
                startDate: Date().addingTimeInterval(-10 * 60),
                endDate: Date().addingTimeInterval(4 * 60),
                calendar: "Work"
            )
        ])
        let service = FocusCountdownService(calendarService: calendarService, alertSound: mockSound)

        service.start()
        // Several 0.05s ticks occur within this window, but `remaining` only
        // crosses one integer-second boundary, so the alert should fire once.
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        service.stop()

        XCTAssertEqual(mockSound.playCount, 1)
    }
}

// MARK: - Mocks

private final class MockAlertSound: AlertSoundPlaying {
    private(set) var playCount = 0

    func play() {
        playCount += 1
    }
}

@MainActor
private final class SoundAlertMockCalendarService: CalendarServiceProtocol {
    var events: [MeetingEvent]
    init(events: [MeetingEvent]) { self.events = events }
}
