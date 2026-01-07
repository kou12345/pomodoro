import Foundation
import AppKit
import SwiftUI
import Carbon.HIToolbox

/// 強制休憩ウィンドウ管理サービス
@MainActor
final class BreakWindowService: NSObject {
    private var breakWindows: [NSWindow] = []
    private weak var appState: AppState?
    private var keyMonitor: Any?
    private var keyPressStartTime: Date?
    private var isSkipKeyPressed: Bool = false

    /// スキップに必要な長押し時間（秒）
    private let skipHoldDuration: TimeInterval = 3.0

    // MARK: - Initialization

    init(appState: AppState) {
        self.appState = appState
        super.init()
    }

    // MARK: - Window Management

    /// 強制休憩ウィンドウを表示
    func showBreakWindow() {
        guard let appState = appState else { return }

        // 既存のウィンドウをクリア
        hideBreakWindow()

        // 全てのスクリーンにオーバーレイを表示
        for screen in NSScreen.screens {
            let window = createBreakWindow(for: screen, appState: appState)
            breakWindows.append(window)
            window.makeKeyAndOrderFront(nil)
        }

        // グローバルキーモニターを開始
        startKeyMonitor()
    }

    /// 強制休憩ウィンドウを非表示
    func hideBreakWindow() {
        stopKeyMonitor()

        for window in breakWindows {
            window.orderOut(nil)
            window.close()
        }
        breakWindows.removeAll()
    }

    // MARK: - Private Methods

    private func createBreakWindow(for screen: NSScreen, appState: AppState) -> NSWindow {
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        window.level = .screenSaver
        window.isOpaque = false
        window.backgroundColor = .clear
        window.ignoresMouseEvents = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.isReleasedWhenClosed = false

        // SwiftUIビューを設定
        let breakView = BreakOverlayView(appState: appState)
        window.contentView = NSHostingView(rootView: breakView)

        return window
    }

    // MARK: - Key Monitoring

    private func startKeyMonitor() {
        // Cmd + Shift + Esc の長押しを検出
        keyMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.flagsChanged, .keyDown, .keyUp]) { [weak self] event in
            Task { @MainActor in
                self?.handleKeyEvent(event)
            }
        }

        // ローカルモニターも追加（アプリがアクティブな場合）
        NSEvent.addLocalMonitorForEvents(matching: [.flagsChanged, .keyDown, .keyUp]) { [weak self] event in
            Task { @MainActor in
                self?.handleKeyEvent(event)
            }
            return event
        }
    }

    private func stopKeyMonitor() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
        keyPressStartTime = nil
        isSkipKeyPressed = false
    }

    private func handleKeyEvent(_ event: NSEvent) {
        let modifiers = event.modifierFlags
        let isCommandShiftPressed = modifiers.contains([.command, .shift])

        // Escキーのキーコード
        let escKeyCode: UInt16 = 53

        if event.type == .keyDown && event.keyCode == escKeyCode && isCommandShiftPressed {
            if !isSkipKeyPressed {
                // 長押し開始
                isSkipKeyPressed = true
                keyPressStartTime = Date()
                startSkipTimer()
            }
        } else if event.type == .keyUp && event.keyCode == escKeyCode {
            // キーが離された
            isSkipKeyPressed = false
            keyPressStartTime = nil
        } else if event.type == .flagsChanged {
            // 修飾キーの状態が変わった
            if !isCommandShiftPressed {
                isSkipKeyPressed = false
                keyPressStartTime = nil
            }
        }
    }

    private func startSkipTimer() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(skipHoldDuration * 1_000_000_000))

            // 3秒後にまだ押されているか確認
            if isSkipKeyPressed,
               let startTime = keyPressStartTime,
               Date().timeIntervalSince(startTime) >= skipHoldDuration {
                appState?.skipBreak()
            }
        }
    }
}
