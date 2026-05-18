import SwiftUI

struct PlayerView: View {
    let state: PlayerState

    var body: some View {
        ZStack {
            tail
                .offset(x: 35, y: 6)

            bodyShape
            ears
            face
        }
        .rotationEffect(state == .jumping ? .degrees(-7) : .degrees(0))
        .scaleEffect(state == .hit ? 0.94 : 1)
        .animation(.spring(response: 0.22, dampingFraction: 0.7), value: state)
        .accessibilityLabel("汪喵混合主角")
    }

    private var bodyShape: some View {
        RoundedRectangle(cornerRadius: 22)
            .fill(
                LinearGradient(
                    colors: [Color.orange, Color.yellow.opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.white.opacity(0.9), lineWidth: 4)
            )
            .frame(width: 70, height: 58)
            .shadow(color: .black.opacity(0.18), radius: 5, y: 4)
    }

    private var ears: some View {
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
    }

    private var face: some View {
        VStack(spacing: 5) {
            HStack(spacing: 18) {
                Circle()
                    .fill(Color.black)
                    .frame(width: 7, height: 7)
                Circle()
                    .fill(Color.black)
                    .frame(width: 7, height: 7)
            }

            Text(state == .hit ? "×" : "ᴥ")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color.black.opacity(0.78))
        }
        .offset(y: -1)
    }

    private var tail: some View {
        Capsule()
            .fill(Color.brown)
            .frame(width: 34, height: 13)
            .rotationEffect(.degrees(state == .jumping ? -25 : -8))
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

#Preview {
    PlayerView(state: .running)
        .frame(width: 120, height: 120)
        .padding()
}
