import CoreGraphics
import Foundation

final class GameViewModel: ObservableObject {
    @Published private(set) var player = Player(
        position: CGPoint(x: 130, y: 250),
        size: CGSize(width: 76, height: 76),
        velocityY: 0,
        state: .running,
        isOnGround: true
    )
    @Published private(set) var obstacles: [Obstacle] = []
    @Published private(set) var score = 0
    @Published private(set) var highScore = UserDefaults.standard.integer(forKey: highScoreKey)
    @Published private(set) var gameState: GameState = .ready

    private static let highScoreKey = "game02.highScore"
    private let groundInset: CGFloat = 74
    private let gravity: CGFloat = 2_250
    private let jumpImpulse: CGFloat = -860
    private let baseSpeed: CGFloat = 270
    private let maxSpeedBonus: CGFloat = 180
    private var lastUpdateTime: TimeInterval?
    private var spawnTimer: TimeInterval = 0
    private var nextSpawnDelay: TimeInterval = 1.25
    private var gameTime: TimeInterval = 0
    private var playSize: CGSize = .zero
    private var obstacleCursor = 0

    var statusText: String {
        switch gameState {
        case .ready:
            return "汪喵出發！"
        case .playing:
            return "跑跑跑！"
        case .gameOver:
            return "哎呀，撞到寵物用品了！"
        }
    }

    func configurePlayArea(size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        playSize = size
        let groundY = groundY(in: size)

        if gameState == .ready || gameState == .gameOver {
            player.position = CGPoint(x: max(96, size.width * 0.18), y: groundY - player.size.height / 2)
            player.velocityY = 0
            player.isOnGround = true
            player.state = gameState == .gameOver ? .hit : .running
        }
    }

    func tick(at date: Date, playAreaSize: CGSize) {
        configurePlayArea(size: playAreaSize)

        guard gameState == .playing else {
            lastUpdateTime = date.timeIntervalSinceReferenceDate
            return
        }

        let now = date.timeIntervalSinceReferenceDate
        let deltaTime = min(now - (lastUpdateTime ?? now), 1.0 / 20.0)
        lastUpdateTime = now
        update(deltaTime: deltaTime)
    }

    func startOrJump() {
        switch gameState {
        case .ready:
            startGame()
        case .playing:
            jump()
        case .gameOver:
            restartGame()
        }
    }

    func startGame() {
        resetRound()
        gameState = .playing
        player.state = .running
    }

    func restartGame() {
        resetRound()
        gameState = .playing
        player.state = .running
    }

    func jump() {
        guard gameState == .playing, player.isOnGround else { return }
        player.velocityY = jumpImpulse
        player.isOnGround = false
        player.state = .jumping
    }

    private func update(deltaTime: TimeInterval) {
        let dt = CGFloat(deltaTime)
        gameTime += deltaTime
        updatePlayer(deltaTime: dt)
        spawnObstacleIfNeeded(deltaTime: deltaTime)
        updateObstacles(deltaTime: dt)
        updateScore(deltaTime: deltaTime)
        checkCollisions()
    }

    private func updatePlayer(deltaTime: CGFloat) {
        let groundY = groundY(in: playSize)
        player.velocityY += gravity * deltaTime
        player.position.y += player.velocityY * deltaTime

        let groundedCenterY = groundY - player.size.height / 2
        if player.position.y >= groundedCenterY {
            player.position.y = groundedCenterY
            player.velocityY = 0
            player.isOnGround = true
            player.state = .running
        }
    }

    private func spawnObstacleIfNeeded(deltaTime: TimeInterval) {
        spawnTimer += deltaTime
        guard spawnTimer >= nextSpawnDelay else { return }

        spawnTimer = 0
        nextSpawnDelay = max(0.85, 1.25 - min(gameTime * 0.012, 0.32))

        let type = ObstacleType.allCases[obstacleCursor % ObstacleType.allCases.count]
        obstacleCursor += 1
        let groundY = groundY(in: playSize)
        let startX = playSize.width + type.size.width
        let centerY = groundY - type.size.height / 2
        obstacles.append(Obstacle(type: type, position: CGPoint(x: startX, y: centerY), size: type.size))
    }

    private func updateObstacles(deltaTime: CGFloat) {
        let speed = baseSpeed + min(CGFloat(score) * 0.08, maxSpeedBonus)

        for index in obstacles.indices {
            obstacles[index].position.x -= speed * deltaTime

            if !obstacles[index].hasScored && obstacles[index].position.x + obstacles[index].size.width / 2 < player.position.x {
                obstacles[index].hasScored = true
                score += obstacles[index].type.scoreBonus
            }
        }

        obstacles.removeAll { $0.position.x + $0.size.width < -20 }
    }

    private func updateScore(deltaTime: TimeInterval) {
        score += Int(deltaTime * 18)
    }

    private func checkCollisions() {
        guard obstacles.contains(where: { $0.collisionRect.intersects(player.collisionRect) }) else { return }
        gameState = .gameOver
        player.state = .hit
        saveHighScoreIfNeeded()
    }

    private func resetRound() {
        obstacles.removeAll()
        score = 0
        gameTime = 0
        spawnTimer = 0
        nextSpawnDelay = 0.95
        lastUpdateTime = nil
        obstacleCursor = 0
        let groundY = groundY(in: playSize)
        player.position = CGPoint(x: max(96, playSize.width * 0.18), y: groundY - player.size.height / 2)
        player.velocityY = 0
        player.isOnGround = true
    }

    private func saveHighScoreIfNeeded() {
        guard score > highScore else { return }
        highScore = score
        UserDefaults.standard.set(score, forKey: Self.highScoreKey)
    }

    private func groundY(in size: CGSize) -> CGFloat {
        max(180, size.height - groundInset)
    }
}
