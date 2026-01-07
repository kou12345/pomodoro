import Foundation
import SQLite

/// SQLiteデータベース管理クラス
final class DatabaseManager {
    private var db: Connection?

    // テーブル定義
    private let records = Table("pomodoro_records")
    private let id = Expression<Int64>("id")
    private let date = Expression<Date>("date")
    private let completedPomodoros = Expression<Int>("completed_pomodoros")
    private let totalWorkMinutes = Expression<Int>("total_work_minutes")
    private let skipCount = Expression<Int>("skip_count")
    private let interruptCount = Expression<Int>("interrupt_count")

    // MARK: - Initialization

    init() {
        setupDatabase()
    }

    // MARK: - Setup

    private func setupDatabase() {
        do {
            let dbPath = getDatabasePath()
            db = try Connection(dbPath)
            try createTables()
        } catch {
            print("データベース初期化エラー: \(error.localizedDescription)")
        }
    }

    private func getDatabasePath() -> String {
        let appSupportPath = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!

        let pomodoroDir = appSupportPath.appendingPathComponent("pomodoro")

        // ディレクトリが存在しない場合は作成
        if !FileManager.default.fileExists(atPath: pomodoroDir.path) {
            try? FileManager.default.createDirectory(
                at: pomodoroDir,
                withIntermediateDirectories: true,
                attributes: nil
            )
        }

        return pomodoroDir.appendingPathComponent("pomodoro.db").path
    }

    private func createTables() throws {
        try db?.run(records.create(ifNotExists: true) { table in
            table.column(id, primaryKey: .autoincrement)
            table.column(date, unique: true)
            table.column(completedPomodoros, defaultValue: 0)
            table.column(totalWorkMinutes, defaultValue: 0)
            table.column(skipCount, defaultValue: 0)
            table.column(interruptCount, defaultValue: 0)
        })
    }

    // MARK: - CRUD Operations

    /// 記録を保存または更新
    func saveOrUpdateRecord(_ record: PomodoroRecord) {
        do {
            // 同じ日付のレコードを検索
            let query = records.filter(date == record.date)

            if let existingRecord = try db?.pluck(query) {
                // 既存のレコードを更新
                try db?.run(query.update(
                    completedPomodoros <- record.completedPomodoros,
                    totalWorkMinutes <- record.totalWorkMinutes,
                    skipCount <- record.skipCount,
                    interruptCount <- record.interruptCount
                ))
            } else {
                // 新しいレコードを挿入
                try db?.run(records.insert(
                    date <- record.date,
                    completedPomodoros <- record.completedPomodoros,
                    totalWorkMinutes <- record.totalWorkMinutes,
                    skipCount <- record.skipCount,
                    interruptCount <- record.interruptCount
                ))
            }
        } catch {
            print("記録保存エラー: \(error.localizedDescription)")
        }
    }

    /// 特定の日付の記録を取得
    func getRecord(for targetDate: Date) -> PomodoroRecord? {
        do {
            let startOfDay = Calendar.current.startOfDay(for: targetDate)
            let query = records.filter(date == startOfDay)

            if let row = try db?.pluck(query) {
                return PomodoroRecord(
                    id: row[id],
                    date: row[date],
                    completedPomodoros: row[completedPomodoros],
                    totalWorkMinutes: row[totalWorkMinutes],
                    skipCount: row[skipCount],
                    interruptCount: row[interruptCount]
                )
            }
        } catch {
            print("記録取得エラー: \(error.localizedDescription)")
        }
        return nil
    }

    /// 指定期間の記録を取得
    func getRecords(from startDate: Date, to endDate: Date) -> [PomodoroRecord] {
        var result: [PomodoroRecord] = []

        do {
            let query = records
                .filter(date >= startDate && date <= endDate)
                .order(date.desc)

            if let db = db {
                for row in try db.prepare(query) {
                    let record = PomodoroRecord(
                        id: row[id],
                        date: row[date],
                        completedPomodoros: row[completedPomodoros],
                        totalWorkMinutes: row[totalWorkMinutes],
                        skipCount: row[skipCount],
                        interruptCount: row[interruptCount]
                    )
                    result.append(record)
                }
            }
        } catch {
            print("記録リスト取得エラー: \(error.localizedDescription)")
        }

        return result
    }

    /// 今日の記録を取得
    func getTodayRecord() -> PomodoroRecord? {
        return getRecord(for: Date())
    }

    /// 過去7日間の記録を取得
    func getWeeklyRecords() -> [PomodoroRecord] {
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: endDate)!
        return getRecords(from: startDate, to: endDate)
    }

    /// 全ての記録を取得
    func getAllRecords() -> [PomodoroRecord] {
        var result: [PomodoroRecord] = []

        do {
            let query = records.order(date.desc)

            if let db = db {
                for row in try db.prepare(query) {
                    let record = PomodoroRecord(
                        id: row[id],
                        date: row[date],
                        completedPomodoros: row[completedPomodoros],
                        totalWorkMinutes: row[totalWorkMinutes],
                        skipCount: row[skipCount],
                        interruptCount: row[interruptCount]
                    )
                    result.append(record)
                }
            }
        } catch {
            print("全記録取得エラー: \(error.localizedDescription)")
        }

        return result
    }

    /// 統計情報を取得
    func getStatistics() -> (totalPomodoros: Int, totalMinutes: Int, avgPomodorosPerDay: Double) {
        do {
            if let db = db {
                let totalPomodoros = try db.scalar(records.select(completedPomodoros.sum)) ?? 0
                let totalMinutes = try db.scalar(records.select(totalWorkMinutes.sum)) ?? 0
                let count = try db.scalar(records.count)

                let avgPerDay = count > 0 ? Double(totalPomodoros) / Double(count) : 0

                return (totalPomodoros, totalMinutes, avgPerDay)
            }
        } catch {
            print("統計取得エラー: \(error.localizedDescription)")
        }

        return (0, 0, 0)
    }
}
