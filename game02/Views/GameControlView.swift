import SwiftUI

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
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.9), lineWidth: 3)
            )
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

#Preview {
    VStack(spacing: 16) {
        GameControlView(gameState: .ready) {}
        GameControlView(gameState: .playing) {}
        GameControlView(gameState: .gameOver) {}
    }
    .padding()
}
