import SpriteKit

final class GameScene: SKScene {
    let mapSize = CGSize(width: 4000, height: 2600)
    let world = SKNode()
    let cam = SKCameraNode()

    var units: [Unit] = []
    var selected: [Unit] = []
    var mines: [Mine] = []
    var playerBase: Unit!
    var enemyBase: Unit!

    var golds: [CGFloat] = [500, 300]
    var gameTime: CGFloat = 0
    var level = 0
    var enemyThinkTimer: CGFloat = 3
    var waveTimer: CGFloat = 60
    var placing: Kind?
    var lastTime: TimeInterval = 0
    var gameOver = false
    var dragged = false
    var startPoint = CGPoint.zero

    let goldLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    let levelLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    let infoLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    let toastLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    let bigLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    let prodPanel = SKNode()

    // MARK: - Setup

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.16, blue: 0.12, alpha: 1)
        view.isMultipleTouchEnabled = true
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        view.addGestureRecognizer(pinch)

        addChild(world)
        camera = cam
        addChild(cam)
        buildMap()
        buildHUD()

        playerBase = Unit(kind: .hq, team: 0)
        add(playerBase, at: CGPoint(x: 400, y: 400))
        let factory = Unit(kind: .factory, team: 0)
        add(factory, at: CGPoint(x: 640, y: 360))
        enemyBase = Unit(kind: .hq, team: 1)
        add(enemyBase, at: CGPoint(x: 3600, y: 2200))

        for _ in 0..<3 { spawn(.worker, team: 0, near: playerBase) }
        for _ in 0..<2 { spawn(.shaas, team: 0, near: factory) }
        for _ in 0..<3 { spawn(.worker, team: 1, near: enemyBase) }
        for _ in 0..<2 { spawn(.soldier, team: 1, near: enemyBase) }

        cam.setScale(1.4)
        cam.position = CGPoint(x: 520, y: 430)
        clampCam()
        toast("اختر المصنع لتصنيع شاص ومدرعات ودبابات")
    }

    func buildMap() {
        let ground = SKSpriteNode(color: SKColor(red: 0.13, green: 0.27, blue: 0.19, alpha: 1), size: mapSize)
        ground.anchorPoint = .zero
        world.addChild(ground)

        let road = CGMutablePath()
        road.move(to: CGPoint(x: 400, y: 400))
        road.addLine(to: CGPoint(x: 1300, y: 700))
        road.addLine(to: CGPoint(x: 2000, y: 1300))
        road.addLine(to: CGPoint(x: 2700, y: 1800))
        road.addLine(to: CGPoint(x: 3600, y: 2200))
        let r = SKShapeNode(path: road)
        r.strokeColor = SKColor(red: 0.8, green: 0.7, blue: 0.5, alpha: 0.14)
        r.lineWidth = 60
        r.lineJoin = .round
        r.lineCap = .round
        world.addChild(r)

        let grid = CGMutablePath()
        var x: CGFloat = 0
        while x <= mapSize.width { grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: mapSize.height)); x += 100 }
        var y: CGFloat = 0
        while y <= mapSize.height { grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: mapSize.width, y: y)); y += 100 }
        let g = SKShapeNode(path: grid)
        g.strokeColor = SKColor(white: 1, alpha: 0.05)
        g.lineWidth = 1
        world.addChild(g)

        let border = SKShapeNode(rect: CGRect(origin: .zero, size: mapSize))
        border.strokeColor = SKColor(white: 1, alpha: 0.35)
        border.lineWidth = 6
        world.addChild(border)

        for (p, c) in [(CGPoint(x: 450, y: 420), SKColor.cyan), (CGPoint(x: 3550, y: 2150), SKColor.red)] {
            let zone = SKShapeNode(circleOfRadius: 420)
            zone.position = p
            zone.fillColor = c.withAlphaComponent(0.05)
            zone.strokeColor = c.withAlphaComponent(0.2)
            world.addChild(zone)
        }

        let pts: [CGPoint] = [
            CGPoint(x: 300, y: 780), CGPoint(x: 800, y: 700),
            CGPoint(x: 3680, y: 1830), CGPoint(x: 3200, y: 1980),
            CGPoint(x: 1500, y: 900), CGPoint(x: 2000, y: 1300), CGPoint(x: 2600, y: 1700),
            CGPoint(x: 900, y: 1700), CGPoint(x: 3000, y: 800), CGPoint(x: 2000, y: 400),
            CGPoint(x: 2000, y: 2100), CGPoint(x: 700, y: 1250), CGPoint(x: 3300, y: 1300)
        ]
        for p in pts {
            let m = Mine()
            m.position = p
            world.addChild(m)
            mines.append(m)
        }
    }

    func buildHUD() {
        let w = size.width, h = size.height

        goldLabel.fontSize = 22
        goldLabel.horizontalAlignmentMode = .left
        goldLabel.position = CGPoint(x: -w / 2 + 60, y: h / 2 - 45)
        cam.addChild(goldLabel)

        infoLabel.fontSize = 15
        infoLabel.horizontalAlignmentMode = .left
        infoLabel.position = CGPoint(x: -w / 2 + 60, y: h / 2 - 70)
        cam.addChild(infoLabel)

        levelLabel.fontSize = 16
        levelLabel.fontColor = SKColor(red: 1, green: 0.5, blue: 0.5, alpha: 1)
        levelLabel.position = CGPoint(x: 0, y: h / 2 - 40)
        cam.addChild(levelLabel)

        toastLabel.fontSize = 18
        toastLabel.fontColor = .yellow
        toastLabel.position = CGPoint(x: 0, y: h / 2 - 75)
        toastLabel.alpha = 0
        cam.addChild(toastLabel)

        bigLabel.fontSize = 38
        bigLabel.zPosition = 200
        cam.addChild(bigLabel)

        let builds: [(String, Kind)] = [("b_barracks", .barracks), ("b_factory", .factory), ("b_airport", .airport)]
        for (i, b) in builds.enumerated() {
            let pos = CGPoint(x: -w / 2 + 120, y: -h / 2 + 40 + CGFloat(i) * 48)
            cam.addChild(makeButton(b.0, "بناء \(b.1.title) (\(Int(b.1.cost)))", pos))
        }
        cam.addChild(makeButton("army", "تحديد الجيش", CGPoint(x: w / 2 - 120, y: h / 2 - 45)))

        prodPanel.zPosition = 100
        cam.addChild(prodPanel)
    }

    func makeButton(_ name: String, _ text: String, _ pos: CGPoint) -> SKNode {
        let b = SKShapeNode(rectOf: CGSize(width: 170, height: 42), cornerRadius: 12)
        b.fillColor = SKColor(white: 0, alpha: 0.65)
        b.strokeColor = .white
        b.position = pos
        b.zPosition = 100
        b.name = name
        let l = SKLabelNode(fontNamed: "AvenirNext-Bold")
        l.text = text
        l.fontSize = 16
        l.verticalAlignmentMode = .center
        l.name = name
        b.addChild(l)
        return b
    }

    func refreshPanel() {
        prodPanel.removeAllChildren()
        guard selected.count == 1, selected[0].team == 0, selected[0].kind.isBuilding else { return }
        let w = size.width, h = size.height
        for (i, k) in selected[0].kind.produces.enumerated() {
            let pos = CGPoint(x: w / 2 - 120, y: -h / 2 + 40 + CGFloat(i) * 48)
            prodPanel.addChild(makeButton("p_\(i)", "\(k.title) (\(Int(k.cost)))", pos))
        }
    }

    func toast(_ s: String) {
        toastLabel.text = s
        toastLabel.removeAllActions()
        toastLabel.alpha = 1
        toastLabel.run(.sequence([.wait(forDuration: 2.5), .fadeOut(withDuration: 0.5)]))
    }

    // MARK: - Helpers

    func add(_ u: Unit, at p: CGPoint) {
        u.position = p
        world.addChild(u)
        units.append(u)
    }

    @discardableResult
    func spawn(_ k: Kind, team: Int, near b: Unit) -> Unit {
        let u = Unit(kind: k, team: team)
        let a = CGFloat.random(in: 0..<(2 * .pi))
        let r = b.kind.radius + 34
        var p = CGPoint(x: b.position.x + cos(a) * r, y: b.position.y + sin(a) * r)
        p.x = min(max(p.x, 30), mapSize.width - 30)
        p.y = min(max(p.y, 30), mapSize.height - 30)
        add(u, at: p)
        return u
    }

    func popCount(_ team: Int) -> Int {
        units.filter { $0.team == team && !$0.kind.isBuilding && $0.hp > 0 }.count
    }

    func canHit(_ a: Unit, _ t: Unit) -> Bool {
        a.kind.damage > 0 && (!t.kind.isAir || a.kind.antiAir)
    }

    func nearestEnemy(of u: Unit, within r: CGFloat) -> Unit? {
        units.filter { $0.team != u.team && $0.hp > 0 && canHit(u, $0) && dist($0.position, u.position) < r }
             .min { dist($0.position, u.position) < dist($1.position, u.position) }
    }

    func nearestMine(to p: CGPoint) -> Mine? {
        mines.filter { $0.amount > 0 }.min { dist($0.position, p) < dist($1.position, p) }
    }

    func setSelected(_ list: [Unit]) {
        selected.forEach { $0.ring.isHidden = true }
        selected = list
        selected.forEach { $0.ring.isHidden = false }
        refreshPanel()
    }

    // MARK: - Loop

    override func update(_ currentTime: TimeInterval) {
        let dt = lastTime == 0 ? 0 : CGFloat(min(currentTime - lastTime, 0.1))
        lastTime = currentTime
        if gameOver { return }

        gameTime += dt
        level = min(4, Int(gameTime / 150))
        golds[1] += (3 + CGFloat(level) * 1.5) * dt
        goldLabel.text = "💰 \(Int(golds[0]))"
        levelLabel.text = "مستوى العدو: \(level + 1)"

        enemyAI(dt)

        for u in units where u.hp > 0 {
            if u.kind.isBuilding { produce(u, dt) } else { think(u, dt) }
        }
        separate()

        for m in mines { m.label.text = "\(Int(m.amount))" }
        mines.filter { $0.amount <= 0 }.forEach { $0.removeFromParent() }
        mines.removeAll { $0.amount <= 0 }

        for u in units { u.updateBar() }

        let dead = units.filter { $0.hp <= 0 }
        if !dead.isEmpty {
            for d in dead { boom(d); d.removeFromParent() }
            units.removeAll { $0.hp <= 0 }
            if selected.contains(where: { $0.hp <= 0 }) {
                setSelected(selected.filter { $0.hp > 0 })
            }
        }

        updateInfo()

        if enemyBase.hp <= 0 { finish("فزت! 🎉") }
        else if playerBase.hp <= 0 { finish("خسرت") }
    }

    func updateInfo() {
        if selected.count == 1 {
            let s = selected[0]
            infoLabel.text = "\(s.kind.title)  ❤️ \(Int(s.hp))/\(Int(s.kind.maxHP))"
        } else if selected.count > 1 {
            infoLabel.text = "محدد: \(selected.count)"
        } else {
            infoLabel.text = placing == nil ? "" : "المس مكان البناء"
        }
    }

    func finish(_ text: String) {
        gameOver = true
        bigLabel.text = text + "  —  المس للإعادة"
    }

    func boom(_ u: Unit) {
        let c = SKShapeNode(circleOfRadius: u.kind.radius)
        c.position = u.position
        c.fillColor = .orange
        c.strokeColor = .clear
        c.zPosition = 7
        world.addChild(c)
        c.run(.sequence([.group([.scale(to: 2.2, duration: 0.3), .fadeOut(withDuration: 0.3)]), .removeFromParent()]))
    }

    func fire(_ a: Unit, _ t: Unit) {
        let p = CGMutablePath()
        p.move(to: a.position)
        p.addLine(to: t.position)
        let l = SKShapeNode(path: p)
        switch a.kind {
        case .tank: l.strokeColor = .orange; l.lineWidth = 4
        case .plane: l.strokeColor = .red; l.lineWidth = 3
        default: l.strokeColor = .yellow; l.lineWidth = 1.5
        }
        l.zPosition = 6
        world.addChild(l)
        l.run(.sequence([.fadeOut(withDuration: 0.12), .removeFromParent()]))
    }

    // MARK: - Production

    func produce(_ b: Unit, _ dt: CGFloat) {
        guard let k = b.queue.first else { b.prodTimer = 0; return }
        b.prodTimer += dt
        if b.prodTimer >= k.trainTime {
            b.prodTimer = 0
            b.queue.removeFirst()
            spawn(k, team: b.team, near: b)
        }
    }

    func queueProduce(_ index: Int) {
        guard selected.count == 1, selected[0].team == 0, selected[0].kind.isBuilding else { return }
        let b = selected[0]
        guard index < b.kind.produces.count else { return }
        let k = b.kind.produces[index]
        if golds[0] < k.cost { toast("الذهب ما يكفي"); return }
        if popCount(0) + b.queue.count >= 60 { toast("وصلت الحد الأقصى للوحدات"); return }
        golds[0] -= k.cost
        b.queue.append(k)
    }

    func startPlacing(_ k: Kind) {
        if placing == k { placing = nil; toast("تم الإلغاء"); return }
        if golds[0] < k.cost { toast("الذهب ما يكفي"); return }
        placing = k
        toast("المس مكان البناء قرب قاعدتك")
    }

    func place(_ k: Kind, at p: CGPoint) {
        let own = units.filter { $0.team == 0 && $0.kind.isBuilding && $0.hp > 0 }
        var ok = p.x > 100 && p.y > 100 && p.x < mapSize.width - 100 && p.y < mapSize.height - 100
        ok = ok && own.contains { dist($0.position, p) < 520 }
        ok = ok && !units.contains { $0.kind.isBuilding && $0.hp > 0 && dist($0.position, p) < 120 }
        ok = ok && !mines.contains { dist($0.position, p) < 110 }
        if !ok { toast("مكان غير صالح (قرّب من مبانيك وبعيد عن غيرها)"); return }
        if golds[0] < k.cost { toast("الذهب ما يكفي"); placing = nil; return }
        golds[0] -= k.cost
        placing = nil
        let b = Unit(kind: k, team: 0)
        add(b, at: p)
        b.setScale(0.1)
        b.run(.scale(to: 1, duration: 0.3))
        setSelected([b])
    }

    // MARK: - Unit AI

    func think(_ u: Unit, _ dt: CGFloat) {
        if u.kind == .worker { thinkWorker(u, dt); return }

        u.cooldown -= dt
        if let t = u.target, t.hp <= 0 { u.target = nil }
        if u.target == nil && (u.team == 1 || u.dest == nil) {
            u.target = nearestEnemy(of: u, within: u.kind.isAir ? 300 : 240)
        }

        if let t = u.target {
            let d = dist(u.position, t.position) - t.kind.radius
            if d > u.kind.range {
                move(u, toward: t.position, dt)
            } else {
                u.face(t.position)
                if u.cooldown <= 0 {
                    u.cooldown = u.kind.cooldown
                    t.hp -= u.kind.damage
                    t.flash()
                    fire(u, t)
                }
            }
        } else if let d = u.dest {
            if dist(u.position, d) < 8 { u.dest = nil } else { move(u, toward: d, dt) }
        }
    }

    func thinkWorker(_ u: Unit, _ dt: CGFloat) {
        if let d = u.dest {
            if dist(u.position, d) < 8 { u.dest = nil } else { move(u, toward: d, dt) }
            return
        }
        let hq: Unit = u.team == 0 ? playerBase : enemyBase
        if u.carrying > 0 {
            if hq.hp <= 0 { return }
            if dist(u.position, hq.position) < hq.kind.radius + 30 {
                golds[u.team] += u.carrying
                u.carrying = 0
            } else {
                move(u, toward: hq.position, dt)
            }
            return
        }
        if u.mine == nil || u.mine!.amount <= 0 { u.mine = nearestMine(to: hq.position) }
        guard let m = u.mine else { return }
        if dist(u.position, m.position) < m.radius + 24 {
            u.gatherTimer += dt
            if u.gatherTimer >= 2 {
                let take = min(20, m.amount)
                m.amount -= take
                u.carrying = take
                u.gatherTimer = 0
            }
        } else {
            move(u, toward: m.position, dt)
        }
    }

    func move(_ u: Unit, toward p: CGPoint, _ dt: CGFloat) {
        let dx = p.x - u.position.x, dy = p.y - u.position.y
        let d = max(hypot(dx, dy), 0.001)
        let step = min(u.kind.speed * dt, d)
        u.position.x = min(max(u.position.x + dx / d * step, 20), mapSize.width - 20)
        u.position.y = min(max(u.position.y + dy / d * step, 20), mapSize.height - 20)
        u.face(p)
    }

    func separate() {
        let m = units.filter { $0.kind.canMove && !$0.kind.isAir }
        guard m.count > 1 else { return }
        for i in 0..<m.count {
            for j in (i + 1)..<m.count {
                let a = m[i], b = m[j]
                let d = dist(a.position, b.position)
                if d < 32 && d > 0.01 {
                    let push = (32 - d) / 2
                    let nx = (a.position.x - b.position.x) / d
                    let ny = (a.position.y - b.position.y) / d
                    a.position.x += nx * push; a.position.y += ny * push
                    b.position.x -= nx * push; b.position.y -= ny * push
                }
            }
        }
    }

    // MARK: - Enemy AI

    func ensureBuilding(_ k: Kind, after t: CGFloat, offset: CGPoint) {
        guard gameTime >= t, enemyBase.hp > 0, golds[1] >= k.cost else { return }
        if units.contains(where: { $0.team == 1 && $0.kind == k && $0.hp > 0 }) { return }
        golds[1] -= k.cost
        let b = Unit(kind: k, team: 1)
        add(b, at: CGPoint(x: enemyBase.position.x + offset.x, y: enemyBase.position.y + offset.y))
    }

    func enemyAI(_ dt: CGFloat) {
        enemyThinkTimer -= dt
        if enemyThinkTimer <= 0 {
            enemyThinkTimer = 3.5
            ensureBuilding(.barracks, after: 15, offset: CGPoint(x: -170, y: 0))
            ensureBuilding(.factory, after: 150, offset: CGPoint(x: 0, y: -180))
            ensureBuilding(.airport, after: 360, offset: CGPoint(x: -180, y: -180))

            let workers = units.filter { $0.team == 1 && $0.kind == .worker && $0.hp > 0 }.count
            for b in units where b.team == 1 && b.kind.isBuilding && b.hp > 0 && b.queue.count < 2 {
                if popCount(1) >= 60 { break }
                if b.kind == .hq && workers + b.queue.count >= 5 { continue }
                let opts = b.kind.produces.filter { $0.unlockLevel <= level && golds[1] >= $0.cost }
                let pick: Kind? = Bool.random() ? opts.max(by: { $0.cost < $1.cost }) : opts.randomElement()
                if let k = pick {
                    golds[1] -= k.cost
                    b.queue.append(k)
                }
            }
        }

        waveTimer -= dt
        if waveTimer <= 0 {
            waveTimer = max(25, 55 - CGFloat(level) * 7)
            let army = units.filter { $0.team == 1 && $0.kind.canMove && $0.kind != .worker && $0.hp > 0 }
            if army.count >= 3 + level {
                army.forEach { $0.dest = playerBase.position }
            }
        }
    }

    // MARK: - Camera & Touch

    @objc func handlePinch(_ g: UIPinchGestureRecognizer) {
        guard g.state == .changed else { return }
        let s = min(max(cam.xScale / g.scale, 0.7), 3.2)
        cam.setScale(s)
        g.scale = 1
        clampCam()
    }

    func clampCam() {
        let hw = size.width / 2 * cam.xScale, hh = size.height / 2 * cam.yScale
        cam.position.x = min(max(cam.position.x, hw), max(mapSize.width - hw, hw))
        cam.position.y = min(max(cam.position.y, hh), max(mapSize.height - hh, hh))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let v = view else { return }
        startPoint = t.location(in: v)
        dragged = false
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if (event?.allTouches?.count ?? 1) > 1 { dragged = true; return }
        guard let t = touches.first, let v = view else { return }
        let p = t.location(in: v), q = t.previousLocation(in: v)
        if hypot(p.x - startPoint.x, p.y - startPoint.y) > 12 { dragged = true }
        if dragged {
            cam.position.x -= (p.x - q.x) * cam.xScale
            cam.position.y += (p.y - q.y) * cam.yScale
            clampCam()
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, !dragged else { return }

        if gameOver {
            let s = GameScene(size: size)
            s.scaleMode = .resizeFill
            view?.presentScene(s)
            return
        }

        let names = cam.nodes(at: t.location(in: cam)).compactMap { $0.name }
        for n in names {
            if n == "army" {
                let army = units.filter { $0.team == 0 && $0.kind.canMove && $0.kind != .worker && $0.hp > 0 }
                if army.isEmpty { toast("ما عندك جيش") }
                setSelected(army)
                return
            }
            switch n {
            case "b_barracks": startPlacing(.barracks); return
            case "b_factory": startPlacing(.factory); return
            case "b_airport": startPlacing(.airport); return
            default: break
            }
            if n.hasPrefix("p_"), let i = Int(n.dropFirst(2)) {
                queueProduce(i)
                return
            }
        }

        let pt = t.location(in: world)

        if let k = placing {
            place(k, at: pt)
            return
        }

        let hit = units.filter { $0.hp > 0 && dist($0.position, pt) < $0.kind.radius + 10 }
                       .min { dist($0.position, pt) < dist($1.position, pt) }

        if let h = hit {
            if h.team == 0 {
                setSelected([h])
            } else {
                for u in selected where u.kind.canMove && canHit(u, h) {
                    u.target = h
                    u.dest = nil
                }
            }
            return
        }

        if let m = mines.first(where: { dist($0.position, pt) < $0.radius + 14 }) {
            let workers = selected.filter { $0.kind == .worker }
            if !workers.isEmpty {
                for w in workers { w.mine = m; w.dest = nil; w.carrying = 0 }
                toast("العمال يجمعون الذهب")
                return
            }
        }

        var i = 0
        for u in selected where u.kind.canMove {
            let off = CGPoint(x: CGFloat(i % 4) * 40 - 60, y: CGFloat(i / 4) * 40)
            u.dest = CGPoint(x: pt.x + off.x, y: pt.y + off.y)
            u.target = nil
            if u.kind == .worker { u.mine = nil; u.carrying = 0 }
            i += 1
        }
    }
}
