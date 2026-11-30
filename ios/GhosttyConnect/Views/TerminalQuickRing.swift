import CoreGraphics
import Foundation

enum TerminalQuickSlot: Hashable {
    case direction(TerminalQuickDirection)
    case photo
    case sessions
}

/// Geometry and hit-testing for the long-press ring: circular buttons fanned around the finger.
/// Dragging onto a button selects it, and a flick toward one resolves without landing exactly on it.
enum TerminalQuickRing {
    static let radius: CGFloat = 96
    static let buttonDiameter: CGFloat = 64
    static let size: CGFloat = 2 * (radius + buttonDiameter / 2) + 8
    /// Movement inside this distance from the press is a hold, not a choice.
    static let deadZone: CGFloat = 42
    /// Half-width, in degrees, of the wedge that selects a diagonal button by flicking.
    static let diagonalHalfAngle: CGFloat = 12.5

    /// Screen angle in degrees: 0 is right and 90 is down.
    static func angle(of slot: TerminalQuickSlot) -> CGFloat {
        switch slot {
        case .direction(.right): 0
        case .direction(.down): 90
        case .direction(.left): 180
        case .direction(.up): -90
        case .sessions: -45
        case .photo: -135
        }
    }

    static func center(of slot: TerminalQuickSlot, around ring: CGPoint) -> CGPoint {
        let radians = angle(of: slot) * .pi / 180
        return CGPoint(x: ring.x + radius * cos(radians), y: ring.y + radius * sin(radians))
    }

    static func resolve(location: CGPoint, ringCenter: CGPoint, slots: [TerminalQuickSlot]) -> TerminalQuickSlot? {
        if let hit = slots.min(by: { distance(center(of: $0, around: ringCenter), location) < distance(center(of: $1, around: ringCenter), location) }),
           distance(center(of: hit, around: ringCenter), location) <= buttonDiameter / 2 + 4 {
            return hit
        }
        let dx = location.x - ringCenter.x
        let dy = location.y - ringCenter.y
        guard hypot(dx, dy) >= deadZone else { return nil }
        let degrees = atan2(dy, dx) * 180 / .pi
        for slot in slots where slot == .photo || slot == .sessions {
            if abs(wrapped(degrees - angle(of: slot))) <= diagonalHalfAngle { return slot }
        }
        return TerminalQuickDirection.resolve(dx: dx, dy: dy).map { .direction($0) }
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

    private static func wrapped(_ degrees: CGFloat) -> CGFloat {
        var value = degrees.truncatingRemainder(dividingBy: 360)
        if value > 180 { value -= 360 }
        if value < -180 { value += 360 }
        return value
    }
}
