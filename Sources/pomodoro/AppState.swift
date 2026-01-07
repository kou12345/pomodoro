import Foundation
import Combine
import AppKit

/// アプリ全体の状態管理
@MainActor
final class AppState: ObservableObject {
    // MARK: - Published Properties

    @Published var session: PomodoroSession = PomodoroSession()
    @Published var settings: Settings = Settings.load()

    // MARK: - Services

    let timerService = TimerService()
    var notificationService: NotificationService?
    var breakWindowService: BreakWindowService?
    var databaseManager: DatabaseManager?

    // MARK: - Private Properties

    private var cancellables = Set<AnyCancellable>()
    private var workStartTime: Date?

    // MARK: - Initialization

    init() {
        setupTimerSubscription()
        setupDayChangeObserver()
    }

    // MARK: - Timer Actions

    /// タイマー開始
    func startTimer() {
        switch session.state {
        case .idle:
            // 新しい作業セッションを開始
            session.state = .working
            session.remainingSeconds = settings.workDuration * 60
            session.isPaused = false
            session.sessionStartTime = Date()
            workStartTime = Date()
            timerService.start()
            notificationService?.playStartSound()
            notificationService?.sendNotification(title: "ポモドーロ", body: "作業を開始しました")

        case .working, .shortBreak, .longBreak:
            if session.isPaused {
                // 一時停止から再開
                session.isPaused = false
                timerService.start()
            }
        }
    }

    /// タイマー一時停止
    func pauseTimer() {
        guard !session.isPaused else { return }
        session.isPaused = true
        timerService.stop()
    }

    /// タイマーリセット
    func resetTimer() {
        timerService.stop()

        // 作業中にリセットした場合は中断としてカウント
        if session.state == .working {
            session.todayInterruptCount += 1
            recordWorkTime()
        }

        // 休憩画面を閉じる
        breakWindowService?.hideBreakWindow()

        session.state = .idle
        session.remainingSeconds = 0
        session.isPaused = false
        session.sessionStartTime = nil
        workStartTime = nil
    }

    /// 強制休憩をスキップ
    func skipBreak() {
        guard session.state.isBreak else { return }

        session.todaySkipCount += 1
        breakWindowService?.hideBreakWindow()

        // 次の作業セッションへ
        session.state = .working
        session.remainingSeconds = settings.workDuration * 60
        session.isPaused = false
        workStartTime = Date()
        timerService.start()

        notificationService?.sendNotification(title: "ポモドーロ", body: "休憩をスキップしました")

        // スキップをログに記録
        saveRecord()
    }

    // MARK: - Settings

    /// 設定を保存
    func saveSettings() {
        settings.save()
    }

    // MARK: - Private Methods

    private func setupTimerSubscription() {
        timerService.tickPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.handleTick()
            }
            .store(in: &cancellables)
    }

    private func setupDayChangeObserver() {
        NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.handleDayChange()
            }
            .store(in: &cancellables)
    }

    private func handleTick() {
        guard session.remainingSeconds > 0 else { return }

        session.remainingSeconds -= 1

        if session.remainingSeconds == 0 {
            handleTimerComplete()
        }
    }

    private func handleTimerComplete() {
        timerService.stop()

        switch session.state {
        case .working:
            // 作業完了
            session.completedPomodoros += 1
            session.pomodorosInCycle += 1
            recordWorkTime()

            // 長い休憩か短い休憩かを判定
            if session.pomodorosInCycle >= settings.longBreakInterval {
                session.state = .longBreak
                session.remainingSeconds = settings.longBreakDuration * 60
                session.pomodorosInCycle = 0
            } else {
                session.state = .shortBreak
                session.remainingSeconds = settings.shortBreakDuration * 60
            }

            notificationService?.playEndSound()
            notificationService?.sendNotification(title: "ポモドーロ", body: "休憩時間です！")

            // 強制休憩画面を表示
            breakWindowService?.showBreakWindow()
            timerService.start()

        case .shortBreak, .longBreak:
            // 休憩完了
            breakWindowService?.hideBreakWindow()

            session.state = .working
            session.remainingSeconds = settings.workDuration * 60
            workStartTime = Date()

            notificationService?.playStartSound()
            notificationService?.sendNotification(title: "ポモドーロ", body: "休憩終了、次のポモドーロへ")
            timerService.start()

        case .idle:
            break
        }

        // 記録を保存
        saveRecord()
    }

    private func recordWorkTime() {
        guard let startTime = workStartTime else { return }
        let workedSeconds = Int(Date().timeIntervalSince(startTime))
        session.todayWorkSeconds += workedSeconds
        workStartTime = nil
    }

    private func handleDayChange() {
        // 日が変わったら今日のカウントをリセット
        saveRecord()
        session.completedPomodoros = 0
        session.todayWorkSeconds = 0
        session.todaySkipCount = 0
        session.todayInterruptCount = 0
    }

    private func saveRecord() {
        let record = PomodoroRecord(
            date: Calendar.current.startOfDay(for: Date()),
            completedPomodoros: session.completedPomodoros,
            totalWorkMinutes: session.todayWorkSeconds / 60,
            skipCount: session.todaySkipCount,
            interruptCount: session.todayInterruptCount
        )
        databaseManager?.saveOrUpdateRecord(record)
    }
}
