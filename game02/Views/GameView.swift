import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()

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
                .onChange(of: size) { _, newSize in
                    viewModel.configurePlayArea(size: newSize)
                }
                .onAppear {
                    viewModel.configurePlayArea(size: size)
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

#Preview {
    GameView()
        .previewInterfaceOrientation(.landscapeLeft)
}
