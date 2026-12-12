import SpriteKit

final class Mine: SKNode {
    var amount: CGFloat = 2500
    let radius: CGFloat = 42
    let label = SKLabelNode(fontNamed: "AvenirNext-Bold")

    override init() {
        super.init()
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 40))
        path.addLine(to: CGPoint(x: 34, y: 0))
        path.addLine(to: CGPoint(x: 0, y: -40))
        path.addLine(to: CGPoint(x: -34, y: 0))
        path.closeSubpath()
        let gem = SKShapeNode(path: path)
        gem.fillColor = SKColor(red: 0.95, green: 0.78, blue: 0.15, alpha: 1)
        gem.strokeColor = SKColor(red: 1, green: 0.95, blue: 0.6, alpha: 1)
        gem.lineWidth = 3
        addChild(gem)

        label.fontSize = 14
        label.fontColor = .white
        label.position = CGPoint(x: 0, y: -62)
        addChild(label)
        zPosition = 0.5
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
