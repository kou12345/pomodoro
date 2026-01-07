import Foundation
import UserNotifications
import AVFoundation
import AppKit

/// 通知とサウンド管理サービス
final class NotificationService: NSObject {
    private var audioPlayer: AVAudioPlayer?
    private weak var appState: AppState?

    // MARK: - Initialization

    init(appState: AppState) {
        self.appState = appState
        super.init()
        requestNotificationPermission()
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
    func playStartSound() {
        playSound(named: "chime")
    }

    /// 終了音を再生
    func playEndSound() {
        playSound(named: "bell")
    }

    private func playSound(named name: String) {
        // バンドル内のサウンドファイルを探す
        if let url = Bundle.module.url(forResource: name, withExtension: "aiff", subdirectory: "Sounds") {
            playSound(url: url)
        } else {
            // システムサウンドをフォールバックとして使用
            playSystemSound(named: name)
        }
    }

    private func playSound(url: URL) {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.volume = appState?.settings.soundVolume ?? 0.5
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            print("サウンド再生エラー: \(error.localizedDescription)")
            playSystemSound(named: "Ping")
        }
    }

    private func playSystemSound(named name: String) {
        // システムサウンドを使用
        if let sound = NSSound(named: NSSound.Name(name == "chime" ? "Ping" : "Blow")) {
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
