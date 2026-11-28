import Foundation
import Combine

@MainActor
final class TimelineViewModel: ObservableObject {

    @Published var selectedEra: Era? = nil
    @Published var selectedEvent: HistoryContent? = nil
    @Published private(set) var filteredEvents: [HistoryContent] = []

    private let repo: ContentRepositoryProtocol = ContentRepository.shared
    private var allEvents: [HistoryContent] = []

    func load() {
        // 연도가 있는 콘텐츠만 타임라인에 표시, 연도 순 정렬
        allEvents = repo.fetchAll()
            .filter { $0.year != nil }
            .sorted { ($0.year ?? 0) < ($1.year ?? 0) }
        applyFilter()
    }

    func applyFilter() {
        if let era = selectedEra {
            filteredEvents = allEvents.filter { $0.era == era }
        } else {
            filteredEvents = allEvents
        }
    }
}

extension TimelineViewModel {
    // selectedEra 변경 시 자동 필터 적용을 위해 didSet 처리
    func setEra(_ era: Era?) {
        selectedEra = era
        applyFilter()
    }
}
