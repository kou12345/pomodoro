import SwiftUI
import ServiceManagement

/// 設定画面ビュー
struct SettingsView: View {
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var workDuration: Double
    @State private var shortBreakDuration: Double
    @State private var longBreakDuration: Double
    @State private var longBreakInterval: Double
    @State private var launchAtLogin: Bool
    @State private var soundVolume: Double

    init(appState: AppState) {
        self.appState = appState
        _workDuration = State(initialValue: Double(appState.settings.workDuration))
        _shortBreakDuration = State(initialValue: Double(appState.settings.shortBreakDuration))
        _longBreakDuration = State(initialValue: Double(appState.settings.longBreakDuration))
        _longBreakInterval = State(initialValue: Double(appState.settings.longBreakInterval))
        _launchAtLogin = State(initialValue: appState.settings.launchAtLogin)
        _soundVolume = State(initialValue: Double(appState.settings.soundVolume))
    }

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            HStack {
                Text("設定")
                    .font(.headline)
                Spacer()
                Button("完了") {
                    saveSettings()
                    dismiss()
                }
                .keyboardShortcut(.return)
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            // 設定項目
            Form {
                Section("タイマー設定") {
                    HStack {
                        Text("作業時間")
                        Spacer()
                        Text("\(Int(workDuration))分")
                            .foregroundColor(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    }
                    Slider(value: $workDuration, in: 1...60, step: 1)

                    HStack {
                        Text("短い休憩")
                        Spacer()
                        Text("\(Int(shortBreakDuration))分")
                            .foregroundColor(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    }
                    Slider(value: $shortBreakDuration, in: 1...30, step: 1)

                    HStack {
                        Text("長い休憩")
                        Spacer()
                        Text("\(Int(longBreakDuration))分")
                            .foregroundColor(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    }
                    Slider(value: $longBreakDuration, in: 1...60, step: 1)

                    HStack {
                        Text("長い休憩の間隔")
                        Spacer()
                        Text("\(Int(longBreakInterval))ポモドーロ")
                            .foregroundColor(.secondary)
                            .frame(width: 100, alignment: .trailing)
                    }
                    Slider(value: $longBreakInterval, in: 2...8, step: 1)
                }

                Section("サウンド") {
                    HStack {
                        Text("音量")
                        Spacer()
                        Text("\(Int(soundVolume * 100))%")
                            .foregroundColor(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    }
                    Slider(value: $soundVolume, in: 0...1, step: 0.1)

                    Button("テスト再生") {
                        appState.notificationService?.playStartSound()
                    }
                }

                Section("システム") {
                    Toggle("ログイン時に起動", isOn: $launchAtLogin)
                        .onChange(of: launchAtLogin) { _, newValue in
                            setLaunchAtLogin(newValue)
                        }
                }

                Section("統計") {
                    HStack {
                        Text("今日の完了")
                        Spacer()
                        Text("\(appState.session.completedPomodoros) ポモドーロ")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("今日の作業時間")
                        Spacer()
                        Text(formatWorkTime(appState.session.todayWorkSeconds))
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("スキップ回数")
                        Spacer()
                        Text("\(appState.session.todaySkipCount)回")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("中断回数")
                        Spacer()
                        Text("\(appState.session.todayInterruptCount)回")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 400, height: 500)
    }

    // MARK: - Private Methods

    private func saveSettings() {
        appState.settings.workDuration = Int(workDuration)
        appState.settings.shortBreakDuration = Int(shortBreakDuration)
        appState.settings.longBreakDuration = Int(longBreakDuration)
        appState.settings.longBreakInterval = Int(longBreakInterval)
        appState.settings.launchAtLogin = launchAtLogin
        appState.settings.soundVolume = Float(soundVolume)
        appState.saveSettings()
    }

    private func formatWorkTime(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 {
            return "\(hours)時間\(minutes)分"
        } else {
            return "\(minutes)分"
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("ログイン時起動の設定エラー: \(error.localizedDescription)")
        }
    }
}

#Preview {
    SettingsView(appState: AppState())
}
