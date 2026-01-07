import SwiftUI

/// ポモドーロアプリのエントリーポイント
@main
struct PomodoroApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // メニューバーアプリなので、メインウィンドウは不要
        SwiftUI.Settings {
            EmptyView()
        }
    }
}
