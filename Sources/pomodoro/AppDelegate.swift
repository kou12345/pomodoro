import AppKit
import SwiftUI
import Combine

/// アプリケーションデリゲート - メニューバーと権限管理
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var appState: AppState?
    private var cancellables = Set<AnyCancellable>()

    // MARK: - NSApplicationDelegate

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Dockアイコンを非表示
        NSApp.setActivationPolicy(.accessory)

        // AppStateを初期化
        let state = AppState()
        self.appState = state

        // サービスを初期化
        state.notificationService = NotificationService(appState: state)
        state.breakWindowService = BreakWindowService(appState: state)
        state.databaseManager = DatabaseManager()

        // 今日の記録を読み込み
        if let todayRecord = state.databaseManager?.getTodayRecord() {
            state.session.completedPomodoros = todayRecord.completedPomodoros
            state.session.todayWorkSeconds = todayRecord.totalWorkMinutes * 60
            state.session.todaySkipCount = todayRecord.skipCount
            state.session.todayInterruptCount = todayRecord.interruptCount
        }

        // メニューバーを設定
        setupStatusItem()

        // 状態変化を監視してメニューバーを更新
        state.$session
            .receive(on: DispatchQueue.main)
            .sink { [weak self] session in
                self?.updateStatusItemTitle(session: session)
            }
            .store(in: &cancellables)
    }

    func applicationWillTerminate(_ notification: Notification) {
        // アプリ終了時に記録を保存
        if let appState = appState {
            let record = PomodoroRecord(
                date: Calendar.current.startOfDay(for: Date()),
                completedPomodoros: appState.session.completedPomodoros,
                totalWorkMinutes: appState.session.todayWorkSeconds / 60,
                skipCount: appState.session.todaySkipCount,
                interruptCount: appState.session.todayInterruptCount
            )
            appState.databaseManager?.saveOrUpdateRecord(record)
        }
    }

    // MARK: - Status Item Setup

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        guard let statusItem = statusItem,
              let button = statusItem.button else { return }

        button.title = "🍅"
        button.action = #selector(togglePopover)
        button.target = self

        // ポップオーバーを設定
        let popover = NSPopover()
        popover.contentSize = NSSize(width: 200, height: 280)
        popover.behavior = .transient
        popover.animates = true

        if let appState = appState {
            popover.contentViewController = NSHostingController(
                rootView: MenuBarView(appState: appState)
            )
        }

        self.popover = popover
    }

    private func updateStatusItemTitle(session: PomodoroSession) {
        statusItem?.button?.title = session.menuBarDisplay
    }

    // MARK: - Actions

    @objc private func togglePopover() {
        guard let popover = popover,
              let button = statusItem?.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)

            // ポップオーバーがアクティブになるようにする
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
