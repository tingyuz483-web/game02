import CoreGraphics
import Foundation

enum ObstacleType: CaseIterable {
    case dogCan
    case catTower
    case yarnPile

    var title: String {
        switch self {
        case .dogCan:
            return "狗罐頭"
        case .catTower:
            return "貓跳台"
        case .yarnPile:
            return "毛線球"
        }
    }

    var emoji: String {
        switch self {
        case .dogCan:
            return "🥫"
        case .catTower:
            return "🪜"
        case .yarnPile:
            return "🧶"
        }
    }

    var size: CGSize {
        switch self {
        case .dogCan:
            return CGSize(width: 48, height: 44)
        case .catTower:
            return CGSize(width: 58, height: 82)
        case .yarnPile:
            return CGSize(width: 56, height: 50)
        }
    }

    var scoreBonus: Int {
        switch self {
        case .dogCan:
            return 8
        case .catTower:
            return 14
        case .yarnPile:
            return 10
        }
    }
}

struct Obstacle: Identifiable {
    let id = UUID()
    let type: ObstacleType
    var position: CGPoint
    let size: CGSize
    var hasScored: Bool = false

    var collisionRect: CGRect {
        CGRect(
            x: position.x - size.width * 0.42,
            y: position.y - size.height * 0.46,
            width: size.width * 0.84,
            height: size.height * 0.9
        )
    }
}
