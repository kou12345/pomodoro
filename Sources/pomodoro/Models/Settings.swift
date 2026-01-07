import Foundation

/// ポモドーロアプリの設定モデル
struct Settings: Codable {
    /// 作業時間（分）
    var workDuration: Int = 25

    /// 短い休憩時間（分）
    var shortBreakDuration: Int = 5

    /// 長い休憩時間（分）
    var longBreakDuration: Int = 15

    /// 長い休憩までのポモドーロ数
    var longBreakInterval: Int = 4

    /// ログイン時に起動
    var launchAtLogin: Bool = false

    /// サウンド音量（0.0 ~ 1.0）
    var soundVolume: Float = 0.5

    // MARK: - UserDefaults Keys

    private static let userDefaultsKey = "PomodoroSettings"

    // MARK: - Persistence

    /// 設定を保存
    func save() {
        if let encoded = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(encoded, forKey: Settings.userDefaultsKey)
        }
    }

    /// 設定を読み込み
    static func load() -> Settings {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let settings = try? JSONDecoder().decode(Settings.self, from: data) else {
            return Settings()
        }
        return settings
    }
}
