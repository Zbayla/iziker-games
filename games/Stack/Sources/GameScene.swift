import SpriteKit
#if canImport(UIKit)
import UIKit
#endif

final class GameScene: SKScene {
    private enum Phase { case ready, playing, over }

    private let slabHeight: CGFloat = 30
    private let bestKey = "best"

    private var phase = Phase.ready
    private var tower = Tower()
    private var now: TimeInterval = 0
    private var slabStart: TimeInterval = 0
    private var overAt: TimeInterval = 0

    private let world = SKNode()
    private var moving: SKSpriteNode?
    private let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
    private let hintLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")

    private var unit: CGFloat { min(size.width * 0.56, 340) }
    private var baseY: CGFloat { size.height * 0.24 }

    override init() {
        super.init(size: CGSize(width: 390, height: 844))
        scaleMode = .resizeFill
        addChild(world)
        for label in [scoreLabel, titleLabel, hintLabel] {
            label.fontColor = .white
            label.zPosition = 100
            addChild(label)
        }
        scoreLabel.fontSize = 84
        titleLabel.fontSize = 60
        hintLabel.fontSize = 19
        hintLabel.alpha = 0.85
        reset()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("not used") }

    override func didChangeSize(_ oldSize: CGSize) {
        guard scoreLabel.parent != nil else { return }
        layoutLabels()
        drawTower()
    }

    // MARK: Play

    /// One tap does everything: start, drop, play again.
    func tap() {
        switch phase {
        case .ready:
            phase = .playing
            spawn()
        case .playing:
            drop()
        case .over where now - overAt > 0.6:
            reset()
            phase = .playing
            spawn()
        case .over:
            break
        }
        updateLabels()
    }

    override func update(_ currentTime: TimeInterval) {
        // Coming back from the background must not count as time played.
        if now > 0, currentTime - now > 0.25 { slabStart += currentTime - now }
        now = currentTime
        if phase == .playing { moving?.position.x = screenX(tower.movingX(at: now - slabStart)) }
    }

    private func reset() {
        phase = .ready
        tower = Tower()
        moving?.removeFromParent()
        moving = nil
        world.removeAllActions()
        layoutLabels()
        drawTower()
        updateLabels()
    }

    private func spawn() {
        let level = tower.slabs.count
        let node = slabNode(width: tower.top.width, level: level)
        node.position = CGPoint(x: screenX(tower.movingX(at: 0)), y: levelY(level))
        world.addChild(node)
        moving = node
        slabStart = now
    }

    private func drop() {
        guard let node = moving else { return }
        moving = nil
        let level = tower.slabs.count
        let result = tower.drop(at: tower.movingX(at: now - slabStart))
        node.removeFromParent()

        switch result {
        case .missed:
            fall(node, towards: node.position.x > screenX(tower.top.x) ? 1 : -1)
            endGame()
            return
        case .trimmed(let cut):
            placeSlab(tower.top, level: level)
            let piece = slabNode(width: cut.width, level: level)
            piece.position = CGPoint(x: screenX(cut.x), y: levelY(level))
            fall(piece, towards: cut.x > tower.top.x ? 1 : -1)
            Haptics.hit()
        case .perfect:
            glow(around: placeSlab(tower.top, level: level))
            Haptics.perfect()
        }
        recolor(level: level, animated: true)
        world.run(.moveTo(y: worldY, duration: 0.22), withKey: "climb")
        spawn()
    }

    private func endGame() {
        phase = .over
        overAt = now
        if tower.score > best { UserDefaults.standard.set(tower.score, forKey: bestKey) }
        Haptics.miss()
        // Pull back so the whole tower fits on screen.
        let towerHeight = CGFloat(tower.slabs.count) * slabHeight
        let scale = min(1, size.height * 0.42 / towerHeight)
        let zoom = SKAction.group([
            .scale(to: scale, duration: 0.5),
            .move(to: CGPoint(x: size.width / 2 * (1 - scale), y: baseY * (1 - scale)), duration: 0.5),
        ])
        zoom.timingMode = .easeInEaseOut
        world.run(zoom, withKey: "climb")
    }

    // MARK: Drawing

    private var best: Int { UserDefaults.standard.integer(forKey: bestKey) }
    private var worldY: CGFloat { -CGFloat(max(0, tower.slabs.count - 5)) * slabHeight }

    private func screenX(_ x: Double) -> CGFloat { size.width / 2 + CGFloat(x) * unit }
    private func levelY(_ level: Int) -> CGFloat { baseY + CGFloat(level) * slabHeight }

    private func drawTower() {
        world.removeAllChildren()
        world.setScale(1)
        world.position = CGPoint(x: 0, y: worldY)
        // The first slab stands on a column that runs off the bottom of the screen.
        let base = tower.slabs[0]
        let column = SKSpriteNode(color: color(level: 0, brightness: 0.62),
                                  size: CGSize(width: CGFloat(base.width) * unit, height: size.height))
        column.position = CGPoint(x: screenX(base.x), y: levelY(0) - slabHeight / 2 - size.height / 2)
        world.addChild(column)
        for (level, slab) in tower.slabs.enumerated() { placeSlab(slab, level: level) }
        if phase == .playing { spawn() }
        recolor(level: tower.slabs.count - 1, animated: false)
    }

    @discardableResult
    private func placeSlab(_ slab: Slab, level: Int) -> SKSpriteNode {
        let node = slabNode(width: slab.width, level: level)
        node.position = CGPoint(x: screenX(slab.x), y: levelY(level))
        world.addChild(node)
        return node
    }

    private func slabNode(width: Double, level: Int) -> SKSpriteNode {
        let w = max(1, CGFloat(width) * unit)
        let node = SKSpriteNode(color: color(level: level, brightness: 0.95),
                                size: CGSize(width: w, height: slabHeight))
        // A darker lower edge gives each slab some thickness.
        let edge = SKSpriteNode(color: color(level: level, brightness: 0.72), size: CGSize(width: w, height: 8))
        edge.position.y = -slabHeight / 2 + 4
        edge.zPosition = 1
        node.addChild(edge)
        return node
    }

    private func color(level: Int, brightness: CGFloat) -> SKColor {
        SKColor(hue: hue(level), saturation: 0.58, brightness: brightness, alpha: 1)
    }

    private func hue(_ level: Int) -> CGFloat {
        (0.03 + CGFloat(level) * 0.014).truncatingRemainder(dividingBy: 1)
    }

    /// The sky follows the slabs around the colour wheel, always on the opposite side.
    private func recolor(level: Int, animated: Bool) {
        let sky = SKColor(hue: (hue(level) + 0.6).truncatingRemainder(dividingBy: 1),
                          saturation: 0.55, brightness: 0.24, alpha: 1)
        if animated {
            run(.colorize(with: sky, colorBlendFactor: 1, duration: 0.4), withKey: "sky")
        } else {
            removeAction(forKey: "sky")
            backgroundColor = sky
        }
    }

    private func fall(_ node: SKSpriteNode, towards side: CGFloat) {
        world.addChild(node)
        let drop = SKAction.moveBy(x: side * 60, y: -size.height, duration: 1.1)
        drop.timingMode = .easeIn
        node.run(.sequence([.group([drop, .rotate(byAngle: -side * 1.6, duration: 1.1)]), .removeFromParent()]))
    }

    private func glow(around slab: SKSpriteNode) {
        let ring = SKShapeNode(rect: slab.frame.insetBy(dx: -3, dy: -3), cornerRadius: 4)
        ring.fillColor = .clear
        ring.strokeColor = .white
        ring.lineWidth = 3
        ring.zPosition = 5
        world.addChild(ring)
        ring.run(.sequence([.fadeOut(withDuration: 0.45), .removeFromParent()]))
    }

    private func layoutLabels() {
        let middle = size.width / 2
        scoreLabel.position = CGPoint(x: middle, y: size.height * 0.76)
        titleLabel.position = CGPoint(x: middle, y: size.height * 0.76)
        hintLabel.position = CGPoint(x: middle, y: size.height * 0.71)
    }

    private func updateLabels() {
        scoreLabel.text = "\(tower.score)"
        scoreLabel.isHidden = phase == .ready
        titleLabel.text = "Stack"
        titleLabel.isHidden = phase != .ready
        hintLabel.isHidden = phase == .playing
        hintLabel.text = phase == .over ? "Best \(best). Tap to play again" : "Tap to drop each slab"
    }
}

#if os(iOS)
extension GameScene {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { tap() }
}

@MainActor
private enum Haptics {
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let notice = UINotificationFeedbackGenerator()
    static func hit() { light.impactOccurred() }
    static func perfect() { notice.notificationOccurred(.success) }
    static func miss() { notice.notificationOccurred(.error) }
}
#else
// Lets the scene be drawn on a Mac without an iPhone or Xcode.
private enum Haptics {
    static func hit() {}
    static func perfect() {}
    static func miss() {}
}
#endif
