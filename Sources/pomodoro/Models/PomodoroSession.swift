import Foundation

/// ポモドーロのセッション状態
enum SessionState: String, Codable {
    /// 待機中
    case idle
    /// 作業中
    case working
    /// 短い休憩中
    case shortBreak
    /// 長い休憩中
    case longBreak

    var isBreak: Bool {
        return self == .shortBreak || self == .longBreak
    }

    var displayName: String {
        switch self {
        case .idle:
            return "待機中"
        case .working:
            return "作業中"
        case .shortBreak:
            return "短い休憩"
        case .longBreak:
            return "長い休憩"
        }
    }
}

/// ポモドーロセッションの状態管理
struct PomodoroSession {
    /// 現在の状態
    var state: SessionState = .idle

    /// 残り時間（秒）
    var remainingSeconds: Int = 0

    /// 今日完了したポモドーロ数
    var completedPomodoros: Int = 0

    /// 現在のサイクルでのポモドーロ数（長い休憩のカウント用）
    var pomodorosInCycle: Int = 0

    /// 一時停止中かどうか
    var isPaused: Bool = false

    /// セッション開始時刻
    var sessionStartTime: Date?

    /// 今日の総作業時間（秒）
    var todayWorkSeconds: Int = 0

    /// 今日のスキップ回数
    var todaySkipCount: Int = 0

    /// 今日の中断回数
    var todayInterruptCount: Int = 0

    // MARK: - Computed Properties

    /// 残り時間を「MM:SS」形式で表示
    var timeDisplay: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// メニューバー用の短い表示
    var menuBarDisplay: String {
        switch state {
        case .idle:
            return "🍅"
        case .working:
            return "🍅 \(timeDisplay)"
        case .shortBreak, .longBreak:
            return "☕ \(timeDisplay)"
        }
    }

    /// 次の休憩が長い休憩かどうか
    func isNextBreakLong(settings: Settings) -> Bool {
        return (pomodorosInCycle + 1) >= settings.longBreakInterval
    }
}
