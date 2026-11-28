import Foundation
import Combine

@MainActor
final class StudyViewModel: ObservableObject {

    @Published var selectedEra: Era? = nil
    @Published var selectedTheme: ContentTheme? = nil
    @Published var searchQuery: String = ""
    @Published private(set) var filteredContents: [HistoryContent] = []

    /// 현재 선택된 시대에 실제 컨텐츠가 존재하는 테마만 반환
    var availableThemes: [ContentTheme] {
        let pool: [HistoryContent]
        if let era = selectedEra {
            pool = allContents.filter { $0.era == era }
        } else {
            pool = allContents
        }
        let themeSet = Set(pool.map(\.theme))
        return ContentTheme.allCases.filter { themeSet.contains($0) }
    }

    private let repo: ContentRepositoryProtocol = ContentRepository.shared
    private var allContents: [HistoryContent] = []
    private var cancellables = Set<AnyCancellable>()

    init() {
        // 시대 변경 시 해당 시대에 없는 테마가 선택되어 있으면 리셋
        $selectedEra
            .sink { [weak self] _ in
                guard let self else { return }
                if let theme = self.selectedTheme, !self.availableThemes.contains(theme) {
                    self.selectedTheme = nil
                }
            }
            .store(in: &cancellables)

        // 필터 조건 변경 시 자동 재필터링
        Publishers.CombineLatest3($selectedEra, $selectedTheme, $searchQuery)
            .debounce(for: .milliseconds(150), scheduler: RunLoop.main)
            .sink { [weak self] _ in self?.applyFilter() }
            .store(in: &cancellables)
    }

    func load() {
        allContents = repo.fetchAll()
        applyFilter()
    }

    func toggleBookmark(_ content: HistoryContent) {
        repo.toggleBookmark(contentID: content.id)
        load()
    }

    private func applyFilter() {
        var result = allContents
        if let era = selectedEra { result = result.filter { $0.era == era } }
        if let theme = selectedTheme { result = result.filter { $0.theme == theme } }
        if !searchQuery.isEmpty {
            let q = searchQuery.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(q)
                || $0.tags.contains { $0.lowercased().contains(q) }
            }
        }
        filteredContents = result
    }
}
