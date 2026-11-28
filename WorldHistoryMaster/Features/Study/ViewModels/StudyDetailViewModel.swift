import Foundation
import Combine

@MainActor
final class StudyDetailViewModel: ObservableObject {

    @Published var isBookmarked: Bool
    @Published var isCompleted: Bool
    @Published var studySeconds: Int = 0

    private var content: HistoryContent
    private let repo: ContentRepositoryProtocol = ContentRepository.shared
    private let studyRepo: StudyRepositoryProtocol = StudyRepository.shared
    private var timerTask: Task<Void, Never>?

    init(content: HistoryContent) {
        self.content      = content
        self.isBookmarked = content.isBookmarked
        self.isCompleted  = content.isCompleted
    }

    func toggleBookmark() {
        repo.toggleBookmark(contentID: content.id)
        isBookmarked.toggle()
    }

    func markCompleted() {
        repo.markCompleted(contentID: content.id)
        // 학습 기록 저장 (진도 + 시간)
        let record = StudyRecord(
            id: UUID(),
            date: Date(),
            contentID: content.id,
            duration: TimeInterval(studySeconds),
            completedAt: Date()
        )
        studyRepo.saveRecord(record)
        isCompleted = true

        // 스트릭 위기 알림 스케줄
        let streak = studyRepo.calculateStreak()
        NotificationService.shared.scheduleStreakWarning(streak: streak.currentStreak)
    }

    func unmarkCompleted() {
        repo.unmarkCompleted(contentID: content.id)
        isCompleted = false
    }

    // MARK: - Study Timer

    func startTimer() {
        timerTask?.cancel()
        timerTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                studySeconds += 1
            }
        }
    }

    func stopTimer() {
        timerTask?.cancel()
    }
}
