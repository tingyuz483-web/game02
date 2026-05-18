import SwiftUI
import CoreGraphics
import Foundation
import Observation

struct ContentView: View {
    var body: some View {
        GameView()
    }
}

enum GameState {
    case ready
    case playing
    case gameOver
}

enum PlayerState {
    case running
    case jumping
    case hit
}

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

@Observable
final class GameViewModel {
    private(set) var player = Player(
        position: CGPoint(x: 130, y: 250),
        size: CGSize(width: 76, height: 76),
        velocityY: 0,
        state: .running,
        isOnGround: true
    )
    private(set) var obstacles: [Obstacle] = []
    private(set) var score = 0
    private(set) var highScore = UserDefaults.standard.integer(forKey: highScoreKey)
    private(set) var gameState: GameState = .ready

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

    private func startGame() {
        resetRound()
        gameState = .playing
        player.state = .running
    }

    private func restartGame() {
        resetRound()
        gameState = .playing
        player.state = .running
    }

    private func jump() {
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
        obstacles.append(
            Obstacle(
                type: type,
                position: CGPoint(x: playSize.width + type.size.width, y: groundY - type.size.height / 2),
                size: type.size
            )
        )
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

struct GameView: View {
    @State private var viewModel = GameViewModel()

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let size = geometry.size

                ZStack {
                    background
                    gameLayer(size: size)
                    hud
                    overlayMessage
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.startOrJump()
                }
                .onAppear {
                    viewModel.configurePlayArea(size: size)
                }
                .onChange(of: size) { _, newSize in
                    viewModel.configurePlayArea(size: newSize)
                }
                .onChange(of: timeline.date) { _, date in
                    viewModel.tick(at: date, playAreaSize: size)
                }
            }
        }
        .ignoresSafeArea()
    }

    private var background: some View {
        LinearGradient(
            colors: [Color.cyan.opacity(0.42), Color.green.opacity(0.22), Color.yellow.opacity(0.18)],
            startPoint: .top,
            endPoint: .bottom
        )
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(Color.yellow.opacity(0.65))
                .frame(width: 86, height: 86)
                .padding(.top, 28)
                .padding(.trailing, 64)
        }
    }

    private func gameLayer(size: CGSize) -> some View {
        let groundY = max(180, size.height - 74)

        return ZStack(alignment: .topLeading) {
            clouds(size: size)

            Rectangle()
                .fill(Color.green.opacity(0.82))
                .frame(height: max(0, size.height - groundY))
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.white.opacity(0.9))
                        .frame(height: 4)
                }
                .position(x: size.width / 2, y: groundY + max(0, size.height - groundY) / 2)

            ForEach(viewModel.obstacles) { obstacle in
                ObstacleView(obstacle: obstacle)
                    .position(obstacle.position)
            }

            PlayerView(state: viewModel.player.state)
                .frame(width: viewModel.player.size.width, height: viewModel.player.size.height)
                .position(viewModel.player.position)
        }
    }

    private func clouds(size: CGSize) -> some View {
        ZStack {
            CloudView()
                .frame(width: 96, height: 42)
                .position(x: size.width * 0.22, y: size.height * 0.18)
            CloudView()
                .frame(width: 126, height: 48)
                .position(x: size.width * 0.66, y: size.height * 0.24)
        }
        .opacity(0.78)
    }

    private var hud: some View {
        VStack {
            HStack(alignment: .top) {
                ScoreView(score: viewModel.score, highScore: viewModel.highScore)
                Spacer()
                Text(viewModel.statusText)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(Color.brown)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(.white.opacity(0.85), in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)

            Spacer()

            HStack {
                Spacer()
                GameControlView(gameState: viewModel.gameState) {
                    viewModel.startOrJump()
                }
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 22)
        }
    }

    @ViewBuilder
    private var overlayMessage: some View {
        if viewModel.gameState == .ready || viewModel.gameState == .gameOver {
            VStack(spacing: 10) {
                Text(viewModel.gameState == .ready ? "汪喵小隊準備好了" : "本局分數 \(viewModel.score)")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(Color.brown)
                Text(viewModel.gameState == .ready ? "點一下或按出發開始跑酷" : "避開狗罐頭、貓跳台和毛線球堆")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white, lineWidth: 2)
            )
        }
    }
}

struct PlayerView: View {
    let state: PlayerState

    var body: some View {
        ZStack {
            Capsule()
                .fill(Color.brown)
                .frame(width: 34, height: 13)
                .rotationEffect(.degrees(state == .jumping ? -25 : -8))
                .offset(x: 35, y: 6)

            RoundedRectangle(cornerRadius: 22)
                .fill(LinearGradient(colors: [Color.orange, Color.yellow.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.9), lineWidth: 4))
                .frame(width: 70, height: 58)
                .shadow(color: .black.opacity(0.18), radius: 5, y: 4)

            HStack(spacing: 27) {
                Triangle()
                    .fill(Color.orange)
                    .frame(width: 22, height: 22)
                    .overlay(Triangle().fill(Color.pink.opacity(0.75)).padding(6))
                RoundedRectangle(cornerRadius: 9)
                    .fill(Color.brown)
                    .frame(width: 20, height: 28)
                    .rotationEffect(.degrees(14))
            }
            .offset(y: -35)

            VStack(spacing: 5) {
                HStack(spacing: 18) {
                    Circle().fill(Color.black).frame(width: 7, height: 7)
                    Circle().fill(Color.black).frame(width: 7, height: 7)
                }
                Text(state == .hit ? "×" : "ᴥ")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.black.opacity(0.78))
            }
            .offset(y: -1)
        }
        .rotationEffect(state == .jumping ? .degrees(-7) : .degrees(0))
        .scaleEffect(state == .hit ? 0.94 : 1)
        .animation(.spring(response: 0.22, dampingFraction: 0.7), value: state)
        .accessibilityLabel("汪喵混合主角")
    }
}

struct ObstacleView: View {
    let obstacle: Obstacle

    var body: some View {
        ZStack {
            switch obstacle.type {
            case .dogCan:
                VStack(spacing: 0) {
                    Capsule()
                        .fill(Color.gray.opacity(0.55))
                        .frame(width: 42, height: 10)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.red)
                        .frame(width: 42, height: 34)
                        .overlay(Text("汪").font(.system(size: 17, weight: .black, design: .rounded)).foregroundStyle(.white))
                }
            case .catTower:
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 7).fill(Color.purple.opacity(0.82)).frame(width: 54, height: 14)
                    RoundedRectangle(cornerRadius: 6).fill(Color.mint.opacity(0.9)).frame(width: 18, height: 42)
                    RoundedRectangle(cornerRadius: 7).fill(Color.purple.opacity(0.82)).frame(width: 58, height: 18)
                }
            case .yarnPile:
                ZStack {
                    Circle().fill(Color.blue.opacity(0.88)).frame(width: 50, height: 50)
                    Circle().stroke(Color.white.opacity(0.75), lineWidth: 3).frame(width: 33, height: 33)
                    Text("喵").font(.system(size: 15, weight: .black, design: .rounded)).foregroundStyle(.white)
                }
            }
        }
        .frame(width: obstacle.size.width, height: obstacle.size.height)
        .shadow(color: .black.opacity(0.14), radius: 3, y: 2)
        .accessibilityLabel(obstacle.type.title)
    }
}

struct ScoreView: View {
    let score: Int
    let highScore: Int

    var body: some View {
        HStack(spacing: 14) {
            scoreBadge(title: "跑跑分數", value: score, color: .orange)
            scoreBadge(title: "最會跑紀錄", value: highScore, color: .teal)
        }
    }

    private func scoreBadge(title: String, value: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundStyle(color)
                .monospacedDigit()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white, lineWidth: 1))
    }
}

struct GameControlView: View {
    let gameState: GameState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: iconName)
                    .font(.system(size: 18, weight: .black))
                Text(title)
                    .font(.system(size: 22, weight: .black, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(minWidth: 118, minHeight: 58)
            .padding(.horizontal, 16)
            .background(Color.orange, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.9), lineWidth: 3))
            .shadow(color: .black.opacity(0.18), radius: 5, y: 4)
        }
        .buttonStyle(.plain)
        .keyboardShortcut(.space, modifiers: [])
        .accessibilityLabel(title)
    }

    private var title: String {
        switch gameState {
        case .ready:
            return "出發"
        case .playing:
            return "跳！"
        case .gameOver:
            return "再跑一次"
        }
    }

    private var iconName: String {
        switch gameState {
        case .ready:
            return "play.fill"
        case .playing:
            return "arrow.up"
        case .gameOver:
            return "arrow.clockwise"
        }
    }
}

private struct CloudView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Capsule()
                .fill(.white.opacity(0.9))
                .frame(height: 28)
            HStack(spacing: -8) {
                Circle().fill(.white.opacity(0.9))
                Circle().fill(.white.opacity(0.9)).scaleEffect(1.18)
                Circle().fill(.white.opacity(0.9))
            }
            .padding(.horizontal, 12)
            .offset(y: -9)
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview(traits: .landscapeLeft) {
    ContentView()
}
