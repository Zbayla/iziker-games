func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok    \(what)" : "FAIL  \(what)")
    if !ok { fatalError(what) }
}
func near(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 1e-9 }

var t = Tower()
check(t.drop(at: 0.02) == .perfect && t.top == Slab(x: 0, width: 1), "a near-perfect drop snaps and keeps its width")

t = Tower()
if case .trimmed(let cut) = t.drop(at: 0.25) {
    check(near(t.top.width, 0.75) && near(t.top.x, 0.125), "the overhang is trimmed off")
    check(near(cut.width, 0.25) && near(cut.left, 0.5), "the cut piece starts at the edge, on the right")
} else { check(false, "0.25 off should trim") }

t = Tower()
if case .trimmed(let cut) = t.drop(at: -0.4) {
    check(near(cut.right, -0.5) && near(t.top.left, -0.5), "the cut piece falls on the left too")
} else { check(false, "-0.4 off should trim") }

t = Tower()
check(t.drop(at: 1.1) == .missed && t.score == 0, "missing the tower ends the game without scoring")

t = Tower()
_ = t.drop(at: 0.5)
for _ in 0..<5 { _ = t.drop(at: t.top.x) }
check(near(t.top.width, 0.58) && t.score == 6, "five perfect drops in a row widen the slab")
for _ in 0..<60 { _ = t.drop(at: t.top.x) }
check(near(t.top.width, 1), "the slab never grows past its first width")
check(near(t.crossingTime, 0.75), "the speed has a limit")

t = Tower()
check(near(t.movingX(at: 0), -Tower.travel) && near(t.movingX(at: t.crossingTime), Tower.travel), "the slab sweeps side to side")
_ = t.drop(at: 0)
check(near(t.movingX(at: 0), Tower.travel), "the next slab comes from the other side")
print("Stack: all rules pass")
