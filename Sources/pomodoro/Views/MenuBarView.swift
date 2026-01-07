import SwiftUI

/// メニューバードロップダウンビュー
struct MenuBarView: View {
    @ObservedObject var appState: AppState
    @State private var showingSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // タイマーコントロール
            Group {
                if appState.session.state == .idle {
                    MenuButton(icon: "▶️", title: "開始") {
                        appState.startTimer()
                    }
                } else if appState.session.isPaused {
                    MenuButton(icon: "▶️", title: "再開") {
                        appState.startTimer()
                    }
                } else {
                    MenuButton(icon: "⏸", title: "一時停止") {
                        appState.pauseTimer()
                    }
                }

                MenuButton(icon: "🔄", title: "リセット") {
                    appState.resetTimer()
                }
                .disabled(appState.session.state == .idle)
            }

            Divider()
                .padding(.vertical, 4)

            // 現在の状態表示
            if appState.session.state != .idle {
                HStack {
                    Text(appState.session.state.displayName)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(appState.session.timeDisplay)
                        .monospacedDigit()
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)

                Divider()
                    .padding(.vertical, 4)
            }

            // 今日の統計
            HStack {
                Text("📊 今日:")
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(appState.session.completedPomodoros) ポモドーロ")
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)

            Divider()
                .padding(.vertical, 4)

            // 設定と終了
            MenuButton(icon: "⚙️", title: "設定...") {
                showingSettings = true
            }

            MenuButton(icon: "❌", title: "終了") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(.vertical, 8)
        .frame(width: 200)
        .sheet(isPresented: $showingSettings) {
            SettingsView(appState: appState)
        }
    }
}

/// メニューボタンコンポーネント
struct MenuButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack {
                Text(icon)
                Text(title)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isHovering ? Color.accentColor.opacity(0.2) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovering = hovering
        }
    }
}

#Preview {
    MenuBarView(appState: AppState())
}
