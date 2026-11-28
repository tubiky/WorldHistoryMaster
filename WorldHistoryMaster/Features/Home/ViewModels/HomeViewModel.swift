import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    @Published var todayProgress: Double = 0
    @Published var todayStudiedMinutes: Int = 0
    @Published var streak: Int = 0
    @Published var todayFact: String? = nil
    @Published var todayPerson: HistoryContent? = nil
    @Published var recentContents: [HistoryContent] = []

    private let studyRepo: StudyRepositoryProtocol = StudyRepository.shared
    private let contentRepo: ContentRepositoryProtocol = ContentRepository.shared

    func load() async {
        let targetSeconds = Double(UserProfile.load().dailyTargetMinutes * 60)
        let todayDuration = studyRepo.fetchTodayDuration()
        todayStudiedMinutes = Int(todayDuration / 60)
        todayProgress = min(todayDuration / max(targetSeconds, 1), 1.0)

        let streakInfo = studyRepo.calculateStreak()
        streak = streakInfo.currentStreak

        // 오늘의 역사 — 날짜 seed 기반으로 결정
        loadTodayFact()

        // 오늘의 인물 — theme == .person 콘텐츠 중 날짜 seed로 선택
        let dynastyContents = contentRepo.fetch(by: .person)
        if !dynastyContents.isEmpty {
            let idx = Calendar.current.component(.dayOfYear, from: Date()) % dynastyContents.count
            todayPerson = dynastyContents[idx]
        }

        // 최근 학습 단원 (완료된 콘텐츠 최대 3개)
        recentContents = Array(contentRepo.fetchCompleted().prefix(3))
    }

    private func loadTodayFact() {
        let facts = [
            "1789년 프랑스 혁명이 일어나 인권 선언이 발표되었습니다.",
            "기원전 221년 진의 시황제가 중국을 처음 통일하였습니다.",
            "1517년 루터가 95개조 반박문을 발표하며 종교 개혁이 시작되었습니다.",
            "1492년 콜럼버스가 아메리카 대륙에 도착하였습니다.",
            "1945년 국제 연합(UN)이 창설되었습니다.",
            "기원전 1750년경 함무라비 법전이 만들어졌습니다.",
            "1453년 오스만 제국이 콘스탄티노폴리스를 함락하였습니다.",
        ]
        let idx = Calendar.current.component(.dayOfYear, from: Date()) % facts.count
        todayFact = facts[idx]
    }
}