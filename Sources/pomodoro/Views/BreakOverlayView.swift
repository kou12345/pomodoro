import SwiftUI

/// 強制休憩オーバーレイビュー
struct BreakOverlayView: View {
    @ObservedObject var appState: AppState

    private let messages = [
        "深呼吸をしましょう",
        "目を休めてください",
        "軽くストレッチしましょう",
        "水を飲みましょう",
        "窓の外を眺めましょう",
        "肩の力を抜いてリラックス",
        "少し歩いてみましょう"
    ]

    @State private var currentMessage: String = ""

    var body: some View {
        ZStack {
            // 背景（半透明の暗い色）
            Color.black.opacity(0.85)
                .ignoresSafeArea()

            VStack(spacing: 40) {
                // 休憩タイプ
                Text(appState.session.state == .longBreak ? "長い休憩" : "短い休憩")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))

                // 残り時間
                Text(appState.session.timeDisplay)
                    .font(.system(size: 120, weight: .ultraLight, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()

                // リラックスメッセージ
                Text(currentMessage)
                    .font(.system(size: 24, weight: .light))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)

                Spacer()
                    .frame(height: 60)

                // スキップ方法の説明
                VStack(spacing: 8) {
                    Text("緊急時のスキップ")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))

                    HStack(spacing: 4) {
                        KeySymbol(text: "⌘")
                        Text("+")
                            .foregroundColor(.white.opacity(0.4))
                        KeySymbol(text: "⇧")
                        Text("+")
                            .foregroundColor(.white.opacity(0.4))
                        KeySymbol(text: "esc")
                        Text("を3秒長押し")
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .font(.system(size: 12))
                }
            }
            .padding(.vertical, 100)
        }
        .onAppear {
            currentMessage = messages.randomElement() ?? messages[0]
        }
    }
}

/// キーシンボル表示用のビュー
struct KeySymbol: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(.white.opacity(0.6))
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.15))
            )
    }
}

#Preview {
    BreakOverlayView(appState: AppState())
        .frame(width: 800, height: 600)
}
