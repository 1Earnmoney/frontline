import SpriteKit

func dist(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

enum Kind {
    case hq, barracks, factory, airport
    case worker, soldier, shaas, armored, tank, plane

    var isBuilding: Bool { self == .hq || self == .barracks || self == .factory || self == .airport }
    var isAir: Bool { self == .plane }
    var canMove: Bool { !isBuilding }

    var title: String {
        switch self {
        case .hq: return "المقر"
        case .barracks: return "ثكنة"
        case .factory: return "مصنع"
        case .airport: return "مطار"
        case .worker: return "عامل"
        case .soldier: return "جندي"
        case .shaas: return "شاص"
        case .armored: return "مدرعة"
        case .tank: return "دبابة"
        case .plane: return "طائرة"
        }
    }

    var maxHP: CGFloat {
        switch self {
        case .hq: return 900
        case .barracks: return 450
        case .factory: return 550
        case .airport: return 500
        case .worker: return 45
        case .soldier: return 60
        case .shaas: return 100
        case .armored: return 240
        case .tank: return 380
        case .plane: return 160
        }
    }

    var speed: CGFloat {
        switch self {
        case .worker: return 95
        case .soldier: return 105
        case .shaas: return 170
        case .armored: return 105
        case .tank: return 80
        case .plane: return 250
        default: return 0
        }
    }

    var damage: CGFloat {
        switch self {
        case .soldier: return 8
        case .shaas: return 5
        case .armored: return 11
        case .tank: return 40
        case .plane: return 30
        default: return 0
        }
    }

    var cooldown: CGFloat {
        switch self {
        case .soldier: return 0.8
        case .shaas: return 0.2
        case .armored: return 0.5
        case .tank: return 1.6
        case .plane: return 1.0
        default: return 1
        }
    }

    var range: CGFloat {
        switch self {
        case .soldier: return 120
        case .shaas: return 150
        case .armored: return 160
        case .tank: return 230
        case .plane: return 45
        default: return 0
        }
    }

    var cost: CGFloat {
        switch self {
        case .hq: return 0
        case .barracks: return 150
        case .factory: return 300
        case .airport: return 500
        case .worker: return 50
        case .soldier: return 50
        case .shaas: return 100
        case .armored: return 220
        case .tank: return 350
        case .plane: return 450
        }
    }

    var trainTime: CGFloat {
        switch self {
        case .worker: return 3
        case .soldier: return 4
        case .shaas: return 6
        case .armored: return 9
        case .tank: return 14
        case .plane: return 18
        default: return 1
        }
    }

    var antiAir: Bool {
        switch self {
        case .soldier, .shaas, .armored: return true
        default: return false
        }
    }

    // المستوى الذي يفتح فيه العدو هذي الوحدة
    var unlockLevel: Int {
        switch self {
        case .shaas: return 1
        case .armored, .tank: return 2
        case .plane: return 3
        default: return 0
        }
    }

    var radius: CGFloat {
        switch self {
        case .hq: return 56
        case .barracks, .factory, .airport: return 46
        case .worker: return 14
        case .soldier: return 14
        case .shaas: return 22
        case .armored: return 24
        case .tank: return 26
        case .plane: return 22
        }
    }

    var produces: [Kind] {
        switch self {
        case .hq: return [.worker]
        case .barracks: return [.soldier]
        case .factory: return [.shaas, .armored, .tank]
        case .airport: return [.plane]
        default: return []
        }
    }
}
