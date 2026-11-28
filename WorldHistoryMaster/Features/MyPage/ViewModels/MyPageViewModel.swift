import Foundation
import Combine
import CoreData

@MainActor
final class MyPageViewModel: ObservableObject {

    @Published var weeklyStats: WeeklyStats = WeeklyStats(durations: Array(repeating: 0, count: 7))
    @Published var eraProgress: [Era: Double] = [:]
    @Published var streakInfo: StreakInfo = .empty
    @Published var totalStudyDays: Int = 0
    @Published var totalStudyMinutes: Int = 0
    @Published var totalCompletedContents: Int = 0
    @Published var quizTotalCount: Int = 0
    @Published var quizCorrectCount: Int = 0

    private let studyRepo: StudyRepositoryProtocol = StudyRepository.shared
    private let contentRepo: ContentRepositoryProtocol = ContentRepository.shared

    var quizAccuracy: Double {
        guard quizTotalCount > 0 else { return 0 }
        return Double(quizCorrectCount) / Double(quizTotalCount)
    }

    func load() async {
        weeklyStats = studyRepo.weeklyStats()
        streakInfo  = studyRepo.calculateStreak()

        let allContents       = contentRepo.fetchAll()
        let completedContents = contentRepo.fetchCompleted()
        totalCompletedContents = completedContents.count

        var progress: [Era: Double] = [:]
        for era in Era.allCases {
            let total     = allContents.filter { $0.era == era }.count
            let completed = completedContents.filter { $0.era == era }.count
            progress[era] = total > 0 ? Double(completed) / Double(total) : 0
        }
        eraProgress = progress

        // 총 학습 통계
        loadOverallStats()
    }

    private func loadOverallStats() {
        let ctx = PersistenceController.shared.container.viewContext

        // 학습 기록 통계
        let studyReq = StudyRecordEntity.fetchRequest()
        if let records = try? ctx.fetch(studyReq) {
            let dates = Set(records.map { Calendar.current.startOfDay(for: $0.date) })
            totalStudyDays = dates.count
            totalStudyMinutes = Int(records.reduce(0) { $0 + $1.duration } / 60)
        }

        // 퀴즈 통계
        let quizReq = QuizResultEntity.fetchRequest()
        if let results = try? ctx.fetch(quizReq) {
            quizTotalCount = results.count
            quizCorrectCount = results.filter(\.isCorrect).count
        }
    }
}
