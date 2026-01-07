import Foundation
import UserNotifications
import AppKit

/// 通知とサウンド管理サービス
final class NotificationService: NSObject {
    private weak var appState: AppState?

    // MARK: - Initialization

    init(appState: AppState) {
        self.appState = appState
        super.init()
        // バンドル環境でのみ通知を初期化（swift run 対応）
        if Bundle.main.bundleIdentifier != nil {
            requestNotificationPermission()
        }
    }

    // MARK: - Notification Permission

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("通知権限リクエストエラー: \(error.localizedDescription)")
            }
        }
        UNUserNotificationCenter.current().delegate = self
    }

    // MARK: - Send Notification

    func sendNotification(title: String, body: String) {
        // バンドル環境でのみ通知を送信
        guard Bundle.main.bundleIdentifier != nil else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("通知送信エラー: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Sound Playback

    /// 開始・再開音を再生
    @MainActor
    func playStartSound() {
        playSound(named: "chime")
    }

    /// 終了音を再生
    @MainActor
    func playEndSound() {
        playSound(named: "bell")
    }

    @MainActor
    private func playSound(named name: String) {
        // システムサウンドを使用
        let soundName = name == "chime" ? "Ping" : "Blow"
        if let sound = NSSound(named: NSSound.Name(soundName)) {
            sound.volume = appState?.settings.soundVolume ?? 0.5
            sound.play()
        } else if let sound = NSSound(named: NSSound.Name("Ping")) {
            sound.volume = appState?.settings.soundVolume ?? 0.5
            sound.play()
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // アプリがフォアグラウンドでも通知を表示
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}
