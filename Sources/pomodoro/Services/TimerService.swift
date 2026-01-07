import Foundation
import Combine

/// タイマー管理サービス
final class TimerService: ObservableObject {
    /// タイマーのティック通知
    let tickPublisher = PassthroughSubject<Void, Never>()

    /// タイマー完了通知
    let completedPublisher = PassthroughSubject<Void, Never>()

    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Public Methods

    /// タイマーを開始
    func start() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tickPublisher.send()
        }
        // RunLoopに追加してバックグラウンドでも動作するようにする
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    /// タイマーを停止
    func stop() {
        timer?.invalidate()
        timer = nil
    }

    /// タイマーが動作中かどうか
    var isRunning: Bool {
        return timer != nil && timer!.isValid
    }

    deinit {
        stop()
    }
}
