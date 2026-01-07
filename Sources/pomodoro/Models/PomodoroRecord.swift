import Foundation

/// ポモドーロの記録データモデル
struct PomodoroRecord: Identifiable, Codable {
    /// 一意のID
    var id: Int64?

    /// 記録日（日付のみ、時刻は00:00:00）
    var date: Date

    /// 完了したポモドーロ数
    var completedPomodoros: Int

    /// 総作業時間（分）
    var totalWorkMinutes: Int

    /// スキップ回数
    var skipCount: Int

    /// 中断回数
    var interruptCount: Int

    // MARK: - Initializers

    init(
        id: Int64? = nil,
        date: Date = Calendar.current.startOfDay(for: Date()),
        completedPomodoros: Int = 0,
        totalWorkMinutes: Int = 0,
        skipCount: Int = 0,
        interruptCount: Int = 0
    ) {
        self.id = id
        self.date = date
        self.completedPomodoros = completedPomodoros
        self.totalWorkMinutes = totalWorkMinutes
        self.skipCount = skipCount
        self.interruptCount = interruptCount
    }

    // MARK: - Computed Properties

    /// 日付の文字列表示
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }

    /// 作業時間の表示（時間と分）
    var workTimeDisplay: String {
        let hours = totalWorkMinutes / 60
        let minutes = totalWorkMinutes % 60
        if hours > 0 {
            return "\(hours)時間\(minutes)分"
        } else {
            return "\(minutes)分"
        }
    }
}
