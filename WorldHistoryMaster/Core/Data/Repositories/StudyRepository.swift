import Foundation
import CoreData

// MARK: - Protocol

protocol StudyRepositoryProtocol {
    func saveRecord(_ record: StudyRecord)
    func fetchRecords(from startDate: Date, to endDate: Date) -> [StudyRecord]
    func fetchTodayDuration() -> TimeInterval
    func calculateStreak() -> StreakInfo
    func weeklyStats() -> WeeklyStats
}

// MARK: - Implementation

final class StudyRepository: StudyRepositoryProtocol {

    static let shared = StudyRepository()

    private let persistence = PersistenceController.shared

    private var viewContext: NSManagedObjectContext {
        persistence.container.viewContext
    }

    // MARK: - Save

    func saveRecord(_ record: StudyRecord) {
        let entity = StudyRecordEntity(context: viewContext)
        entity.id          = record.id
        entity.date        = record.date
        entity.contentID   = record.contentID
        entity.duration    = record.duration
        entity.completedAt = record.completedAt
        persistence.save()
    }

    // MARK: - Fetch

    func fetchRecords(from startDate: Date, to endDate: Date) -> [StudyRecord] {
        let req = StudyRecordEntity.fetchRequest()
        req.predicate = NSPredicate(format: "date >= %@ AND date <= %@",
                                    startDate as CVarArg, endDate as CVarArg)
        req.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        return (try? viewContext.fetch(req))?.map { $0.toDomain() } ?? []
    }

    func fetchTodayDuration() -> TimeInterval {
        let start = Date().startOfDay
        let end   = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? start
        return fetchRecords(from: start, to: end).reduce(0) { $0 + $1.duration }
    }

    // MARK: - Streak

    func calculateStreak() -> StreakInfo {
        let req = StudyRecordEntity.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        guard let entities = try? viewContext.fetch(req), !entities.isEmpty else {
            return .empty
        }

        // 날짜 세트 (자정 기준)
        let cal = Calendar.current
        let dates: Set<Date> = Set(entities.map { cal.startOfDay(for: $0.date) })

        var current = 0
        var longest = 0
        var cursor  = cal.startOfDay(for: Date())

        // 오늘부터 역방향으로 연속 일수 계산
        while dates.contains(cursor) {
            current += 1
            longest = max(longest, current)
            cursor  = cal.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }

        let lastDate = entities.first.map { cal.startOfDay(for: $0.date) }
        return StreakInfo(currentStreak: current, longestStreak: longest, lastStudyDate: lastDate)
    }

    // MARK: - Weekly Stats

    func weeklyStats() -> WeeklyStats {
        let cal   = Calendar.current
        let today = Date()
        let monday = today.startOfWeek
        let sunday = cal.date(byAdding: .day, value: 6, to: monday) ?? today

        let records = fetchRecords(from: monday, to: sunday)

        var durations = Array(repeating: TimeInterval(0), count: 7)
        for record in records {
            let weekday = (cal.component(.weekday, from: record.date) + 5) % 7  // 월=0
            durations[weekday] += record.duration
        }
        return WeeklyStats(durations: durations)
    }
}
