import SpriteKit

private func box(_ w: CGFloat, _ h: CGFloat, _ c: CGFloat, _ fill: SKColor,
                 _ x: CGFloat = 0, _ y: CGFloat = 0) -> SKShapeNode {
    let n = SKShapeNode(rectOf: CGSize(width: w, height: h), cornerRadius: c)
    n.fillColor = fill
    n.strokeColor = .white
    n.lineWidth = 1.2
    n.position = CGPoint(x: x, y: y)
    return n
}

private func dot(_ r: CGFloat, _ fill: SKColor, _ x: CGFloat = 0, _ y: CGFloat = 0) -> SKShapeNode {
    let n = SKShapeNode(circleOfRadius: r)
    n.fillColor = fill
    n.strokeColor = .white
    n.lineWidth = 1.2
    n.position = CGPoint(x: x, y: y)
    return n
}

final class Unit: SKNode {
    let kind: Kind
    let team: Int
    var hp: CGFloat
    var target: Unit?
    var dest: CGPoint?
    var cooldown: CGFloat = 0
    var mine: Mine?
    var carrying: CGFloat = 0
    var gatherTimer: CGFloat = 0
    var queue: [Kind] = []
    var prodTimer: CGFloat = 0

    let visual = SKNode()
    let ring: SKShapeNode
    let bar = SKShapeNode()
    let qLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")

    var rotates: Bool { kind.canMove && kind != .worker && kind != .soldier }

    init(kind: Kind, team: Int) {
        self.kind = kind
        self.team = team
        hp = kind.maxHP
        ring = SKShapeNode(circleOfRadius: kind.radius + 12)
        super.init()

        addChild(visual)
        buildVisual()

        ring.strokeColor = .yellow
        ring.lineWidth = 2
        ring.fillColor = .clear
        ring.isHidden = true
        addChild(ring)

        bar.strokeColor = .clear
        addChild(bar)

        qLabel.fontSize = 14
        qLabel.position = CGPoint(x: 0, y: -kind.radius - 20)
        addChild(qLabel)

        zPosition = kind.isBuilding ? 1 : (kind.isAir ? 5 : 2)
        updateBar()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func buildVisual() {
        let tc = team == 0 ? SKColor(red: 0.2, green: 0.55, blue: 1, alpha: 1)
                           : SKColor(red: 1, green: 0.3, blue: 0.3, alpha: 1)
        let dark = SKColor(white: 0.18, alpha: 1)

        switch kind {
        case .hq, .barracks, .factory, .airport:
            let s: CGFloat = kind == .hq ? 104 : 86
            visual.addChild(box(s, s, 14, tc))
            let l = SKLabelNode(fontNamed: "AvenirNext-Bold")
            l.text = kind.title
            l.fontSize = 18
            l.verticalAlignmentMode = .center
            visual.addChild(l)
        case .worker:
            let d = dot(11, SKColor(red: 0.95, green: 0.8, blue: 0.2, alpha: 1))
            d.strokeColor = tc
            d.lineWidth = 3.5
            visual.addChild(d)
        case .soldier:
            visual.addChild(dot(11, tc))
            visual.addChild(box(12, 3, 1, dark, 9, 0))
        case .shaas:
            visual.addChild(box(42, 22, 4, tc))
            visual.addChild(box(13, 18, 3, SKColor(white: 1, alpha: 0.45), 11, 0))
            visual.addChild(dot(4.5, dark, -8, 0))
            visual.addChild(box(15, 3, 1, dark, 0, 0))
        case .armored:
            visual.addChild(box(46, 30, 9, tc))
            visual.addChild(dot(8.5, dark, -2, 0))
            visual.addChild(box(18, 3.5, 1, dark, 14, 0))
        case .tank:
            visual.addChild(box(50, 8, 3, dark, 0, 14))
            visual.addChild(box(50, 8, 3, dark, 0, -14))
            visual.addChild(box(44, 22, 4, tc))
            visual.addChild(dot(10, dark, -2, 0))
            visual.addChild(box(28, 4.5, 1, dark, 18, 0))
        case .plane:
            let pts: [CGPoint] = [
                CGPoint(x: 24, y: 0), CGPoint(x: 4, y: 5), CGPoint(x: -6, y: 22), CGPoint(x: -12, y: 22),
                CGPoint(x: -8, y: 5), CGPoint(x: -18, y: 5), CGPoint(x: -20, y: 10), CGPoint(x: -23, y: 10),
                CGPoint(x: -20, y: 0), CGPoint(x: -23, y: -10), CGPoint(x: -20, y: -10), CGPoint(x: -18, y: -5),
                CGPoint(x: -8, y: -5), CGPoint(x: -12, y: -22), CGPoint(x: -6, y: -22), CGPoint(x: 4, y: -5)
            ]
            let path = CGMutablePath()
            path.addLines(between: pts)
            path.closeSubpath()
            let p = SKShapeNode(path: path)
            p.fillColor = tc
            p.strokeColor = .white
            p.lineWidth = 1.5
            visual.addChild(p)
        }
    }

    func face(_ p: CGPoint) {
        guard rotates else { return }
        visual.zRotation = atan2(p.y - position.y, p.x - position.x)
    }

    func updateBar() {
        let w: CGFloat = kind.isBuilding ? 90 : 36
        let y: CGFloat = kind.radius + 8
        let ratio = max(hp, 0) / kind.maxHP
        bar.path = CGPath(rect: CGRect(x: -w / 2, y: y, width: w * ratio, height: 5), transform: nil)
        bar.fillColor = ratio > 0.5 ? .green : (ratio > 0.25 ? .orange : .red)
        qLabel.text = queue.isEmpty ? "" : "⚙ \(queue.count)"
    }

    func flash() {
        visual.removeAllActions()
        visual.alpha = 0.5
        visual.run(.fadeAlpha(to: 1, duration: 0.15))
    }
}
