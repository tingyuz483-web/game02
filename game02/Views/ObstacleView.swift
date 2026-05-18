import SwiftUI

struct ObstacleView: View {
    let obstacle: Obstacle

    var body: some View {
        ZStack {
            switch obstacle.type {
            case .dogCan:
                dogCan
            case .catTower:
                catTower
            case .yarnPile:
                yarnPile
            }
        }
        .frame(width: obstacle.size.width, height: obstacle.size.height)
        .accessibilityLabel(obstacle.type.title)
    }

    private var dogCan: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.gray.opacity(0.55))
                .frame(width: 42, height: 10)
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.red)
                .frame(width: 42, height: 34)
                .overlay(
                    Text("汪")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                )
        }
        .shadow(color: .black.opacity(0.14), radius: 3, y: 2)
    }

    private var catTower: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 7)
                .fill(Color.purple.opacity(0.82))
                .frame(width: 54, height: 14)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.mint.opacity(0.9))
                .frame(width: 18, height: 42)
            RoundedRectangle(cornerRadius: 7)
                .fill(Color.purple.opacity(0.82))
                .frame(width: 58, height: 18)
        }
        .shadow(color: .black.opacity(0.14), radius: 3, y: 2)
    }

    private var yarnPile: some View {
        ZStack {
            Circle()
                .fill(Color.blue.opacity(0.88))
                .frame(width: 50, height: 50)
            Circle()
                .stroke(Color.white.opacity(0.75), lineWidth: 3)
                .frame(width: 33, height: 33)
            Text("喵")
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.white)
        }
        .shadow(color: .black.opacity(0.14), radius: 3, y: 2)
    }
}

#Preview {
    HStack(spacing: 20) {
        ForEach(ObstacleType.allCases, id: \.self) { type in
            ObstacleView(
                obstacle: Obstacle(
                    type: type,
                    position: .zero,
                    size: type.size
                )
            )
        }
    }
    .padding()
}
