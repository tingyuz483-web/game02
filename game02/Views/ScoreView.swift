import SwiftUI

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
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(.white, lineWidth: 1)
        )
    }
}

#Preview {
    ScoreView(score: 128, highScore: 300)
        .padding()
        .background(Color.cyan.opacity(0.2))
}
