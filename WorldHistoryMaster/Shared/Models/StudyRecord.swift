import Foundation

/// 하루 단위 학습 기록
struct StudyRecord: Identifiable, Codable {
    let id: UUID
    let date: Date           // 학습 날짜 (자정 기준으로 정규화)
    let contentID: UUID
    let duration: TimeInterval
    let completedAt: Date

    // MARK: - Date helpers

    var normalizedDate: Date {
        Calendar.current.startOfDay(for: date)
    }
}

// MARK: - StreakInfo

/// 연속 학습 스트릭 계산 결과
struct StreakInfo {
    let currentStreak: Int
    let longestStreak: Int
    let lastStudyDate: Date?

    static let empty = StreakInfo(currentStreak: 0, longestStreak: 0, lastStudyDate: nil)
}

// MARK: - WeeklyStats

struct WeeklyStats {
    /// 요일별 학습 시간(초) — 인덱스 0 = 월요일
    let durations: [TimeInterval]

    var totalDuration: TimeInterval { durations.reduce(0, +) }
    var activeDayCount: Int { durations.filter { $0 > 0 }.count }
}
