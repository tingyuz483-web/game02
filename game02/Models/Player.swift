import CoreGraphics

struct Player {
    var position: CGPoint
    let size: CGSize
    var velocityY: CGFloat
    var state: PlayerState
    var isOnGround: Bool

    var collisionRect: CGRect {
        CGRect(
            x: position.x - size.width * 0.38,
            y: position.y - size.height * 0.44,
            width: size.width * 0.76,
            height: size.height * 0.82
        )
    }
}
