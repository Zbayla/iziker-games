/// The rules of Stack, with no graphics, so they can be tested on their own.
/// Positions and widths are in units where the first slab is 1 wide and centred on 0.
struct Slab: Equatable {
    var x: Double
    var width: Double
    var left: Double { x - width / 2 }
    var right: Double { x + width / 2 }
}

enum Drop: Equatable {
    case perfect
    case trimmed(cut: Slab)
    case missed
}

struct Tower {
    static let perfectTolerance = 0.03
    static let travel = 1.25
    /// Every run of this many perfect drops makes the slab a little wider again.
    static let streakForGrowth = 5

    private(set) var slabs = [Slab(x: 0, width: 1)]
    private(set) var streak = 0

    var top: Slab { slabs[slabs.count - 1] }
    var score: Int { slabs.count - 1 }

    /// Seconds for the moving slab to cross the screen once. Gets quicker as the tower grows.
    var crossingTime: Double { max(0.75, 1.7 - Double(score) * 0.022) }

    /// Where the moving slab is, `time` seconds after it appeared. Sides alternate.
    func movingX(at time: Double) -> Double {
        let phase = (time / crossingTime).truncatingRemainder(dividingBy: 2)
        let sweep = phase < 1 ? phase : 2 - phase
        let x = -Self.travel + sweep * 2 * Self.travel
        return score.isMultiple(of: 2) ? x : -x
    }

    mutating func drop(at x: Double) -> Drop {
        let below = top
        if abs(x - below.x) <= Self.perfectTolerance {
            streak += 1
            let grow = streak.isMultiple(of: Self.streakForGrowth) ? 0.08 : 0
            slabs.append(Slab(x: below.x, width: min(1, below.width + grow)))
            return .perfect
        }
        streak = 0
        let moving = Slab(x: x, width: below.width)
        let left = max(moving.left, below.left)
        let right = min(moving.right, below.right)
        guard right > left else { return .missed }
        slabs.append(Slab(x: (left + right) / 2, width: right - left))
        let cutWidth = moving.width - (right - left)
        let cutX = x > below.x ? right + cutWidth / 2 : left - cutWidth / 2
        return .trimmed(cut: Slab(x: cutX, width: cutWidth))
    }
}
