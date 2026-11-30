import XCTest
@testable import GhosttyConnect

final class TerminalQuickRingTests: XCTestCase {
    private let center = CGPoint(x: 200, y: 300)
    private let all: [TerminalQuickSlot] = [.direction(.up), .direction(.right), .direction(.down), .direction(.left), .sessions, .photo]

    private func resolve(_ dx: CGFloat, _ dy: CGFloat, slots: [TerminalQuickSlot]? = nil) -> TerminalQuickSlot? {
        TerminalQuickRing.resolve(location: CGPoint(x: center.x + dx, y: center.y + dy), ringCenter: center, slots: slots ?? all)
    }

    func testHoldInsideTheDeadZoneSelectsNothing() {
        XCTAssertNil(resolve(0, 0))
        XCTAssertNil(resolve(20, -20))
    }

    func testFlickingFollowsTheDominantAxisLikeBefore() {
        XCTAssertEqual(resolve(60, 10), .direction(.right))
        XCTAssertEqual(resolve(-60, -10), .direction(.left))
        XCTAssertEqual(resolve(5, -60), .direction(.up))
        XCTAssertEqual(resolve(-5, 60), .direction(.down))
    }

    func testDraggingOntoACircleSelectsItIncludingTheDiagonals() {
        let photo = TerminalQuickRing.center(of: .photo, around: center)
        let sessions = TerminalQuickRing.center(of: .sessions, around: center)
        XCTAssertEqual(resolve(photo.x - center.x, photo.y - center.y), .photo)
        XCTAssertEqual(resolve(sessions.x - center.x, sessions.y - center.y), .sessions)
    }

    func testFlickingAlongADiagonalSelectsItsButton() {
        XCTAssertEqual(resolve(-60, -60), .photo)
        XCTAssertEqual(resolve(60, -60), .sessions)
    }

    func testSteepFlicksNearADiagonalStayOnTheCardinalButton() {
        XCTAssertEqual(resolve(20, -70), .direction(.up))
        XCTAssertEqual(resolve(70, -20), .direction(.right))
    }

    func testMissingDiagonalButtonsFallBackToTheNearestAxis() {
        let cardinals = Array(all.prefix(4))
        XCTAssertEqual(resolve(-70, -60, slots: cardinals), .direction(.left))
        XCTAssertEqual(resolve(70, 60, slots: cardinals), .direction(.right))
    }

    func testRingFitsInsideAPhoneWidth() {
        XCTAssertLessThan(TerminalQuickRing.size, 300)
    }
}
