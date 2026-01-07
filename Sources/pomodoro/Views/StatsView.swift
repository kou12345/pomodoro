import SwiftUI

/// 統計表示ビュー
struct StatsView: View {
    @ObservedObject var appState: AppState
    @State private var weeklyRecords: [PomodoroRecord] = []
    @State private var statistics: (totalPomodoros: Int, totalMinutes: Int, avgPomodorosPerDay: Double) = (0, 0, 0)

    var body: some View {
        VStack(spacing: 20) {
            // ヘッダー
            Text("📊 統計")
                .font(.title2)
                .fontWeight(.bold)

            // 全体統計
            GroupBox("全期間") {
                VStack(spacing: 12) {
                    StatRow(label: "合計ポモドーロ", value: "\(statistics.totalPomodoros)")
                    StatRow(label: "合計作業時間", value: formatMinutes(statistics.totalMinutes))
                    StatRow(label: "1日平均", value: String(format: "%.1f ポモドーロ", statistics.avgPomodorosPerDay))
                }
                .padding(.vertical, 8)
            }

            // 過去7日間
            GroupBox("過去7日間") {
                if weeklyRecords.isEmpty {
                    Text("記録がありません")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    VStack(spacing: 8) {
                        ForEach(weeklyRecords) { record in
                            HStack {
                                Text(record.dateString)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("\(record.completedPomodoros) 🍅")
                                    .fontWeight(.medium)
                                Text(record.workTimeDisplay)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(width: 70, alignment: .trailing)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }

            Spacer()
        }
        .padding()
        .frame(width: 350, height: 400)
        .onAppear {
            loadData()
        }
    }

    // MARK: - Private Methods

    private func loadData() {
        weeklyRecords = appState.databaseManager?.getWeeklyRecords() ?? []
        statistics = appState.databaseManager?.getStatistics() ?? (0, 0, 0)
    }

    private func formatMinutes(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 {
            return "\(hours)時間\(mins)分"
        } else {
            return "\(mins)分"
        }
    }
}

/// 統計行コンポーネント
struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    StatsView(appState: AppState())
}
