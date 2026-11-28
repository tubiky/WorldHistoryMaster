import Foundation
import Combine
import CoreData

// MARK: - Protocol

protocol ContentRepositoryProtocol {
    func fetchAll() -> [HistoryContent]
    func fetch(by era: Era) -> [HistoryContent]
    func fetch(by theme: ContentTheme) -> [HistoryContent]
    func fetchBookmarked() -> [HistoryContent]
    func fetchCompleted() -> [HistoryContent]
    func toggleBookmark(contentID: UUID)
    func markCompleted(contentID: UUID)
    func unmarkCompleted(contentID: UUID)
    func search(query: String) -> [HistoryContent]
    func setLanguage(_ language: AppLanguage)
}

// MARK: - Implementation

final class ContentRepository: ContentRepositoryProtocol {

    static let shared = ContentRepository()

    private let persistence = PersistenceController.shared

    // MARK: - Language Support

    /// 현재 선택된 언어
    private(set) var currentLanguage: AppLanguage = {
        let raw = UserDefaults.standard.string(forKey: "appLanguage") ?? "ko"
        return AppLanguage(rawValue: raw) ?? .korean
    }()

    /// 언어별 콘텐츠 캐시
    private var contentCache: [AppLanguage: [HistoryContent]] = [:]

    /// 현재 언어에 따른 활성 콘텐츠
    private var allContents: [HistoryContent] {
        if let cached = contentCache[currentLanguage] {
            return cached
        }
        let loaded = loadContents(for: currentLanguage)
        contentCache[currentLanguage] = loaded
        return loaded
    }

    /// 콘텐츠 JSON 로드 (세계사 앱은 한국어 콘텐츠만 제공)
    private func loadContents(for language: AppLanguage) -> [HistoryContent] {
        loadJSON(named: "world_history") ?? []
    }

    private func loadJSON(named name: String) -> [HistoryContent]? {
        guard
            let url  = Bundle.main.url(forResource: name, withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let list = try? JSONDecoder().decode([HistoryContent].self, from: data)
        else { return nil }
        return list
    }

    /// 언어 전환 — AppState에서 호출 (앱 재시작 없이 즉시 반영)
    func setLanguage(_ language: AppLanguage) {
        currentLanguage = language
    }

    // MARK: - Core Data State

    /// Core Data에서 읽어온 즐겨찾기/완료 UUID 세트
    private lazy var bookmarkedIDs: Set<UUID> = {
        let req = BookmarkEntity.fetchRequest()
        let entities = (try? persistence.container.viewContext.fetch(req)) ?? []
        return Set(entities.map(\.contentID))
    }()

    private lazy var completedIDs: Set<UUID> = {
        let req = StudyRecordEntity.fetchRequest()
        let entities = (try? persistence.container.viewContext.fetch(req)) ?? []
        return Set(entities.map(\.contentID))
    }()

    // MARK: - Fetch

    func fetchAll() -> [HistoryContent] {
        applyLocalState(to: allContents)
    }

    func fetch(by era: Era) -> [HistoryContent] {
        applyLocalState(to: allContents.filter { $0.era == era })
    }

    func fetch(by theme: ContentTheme) -> [HistoryContent] {
        applyLocalState(to: allContents.filter { $0.theme == theme })
    }

    func fetchBookmarked() -> [HistoryContent] {
        applyLocalState(to: allContents.filter { bookmarkedIDs.contains($0.id) })
    }

    func fetchCompleted() -> [HistoryContent] {
        applyLocalState(to: allContents.filter { completedIDs.contains($0.id) })
    }

    func search(query: String) -> [HistoryContent] {
        guard !query.isEmpty else { return fetchAll() }
        let q = query.lowercased()
        return applyLocalState(to: allContents.filter {
            $0.title.lowercased().contains(q)
            || $0.summary.lowercased().contains(q)
            || $0.tags.contains { $0.lowercased().contains(q) }
        })
    }

    // MARK: - Mutations

    func toggleBookmark(contentID: UUID) {
        let ctx = persistence.container.viewContext
        if bookmarkedIDs.contains(contentID) {
            let req = BookmarkEntity.fetchRequest()
            req.predicate = NSPredicate(format: "contentID == %@", contentID as CVarArg)
            if let entity = try? ctx.fetch(req).first {
                ctx.delete(entity)
                bookmarkedIDs.remove(contentID)
            }
        } else {
            let entity = BookmarkEntity(context: ctx)
            entity.contentID = contentID
            entity.savedAt   = Date()
            bookmarkedIDs.insert(contentID)
        }
        persistence.save()
    }

    func markCompleted(contentID: UUID) {
        guard !completedIDs.contains(contentID) else { return }
        let ctx = persistence.container.viewContext
        let entity = StudyRecordEntity(context: ctx)
        entity.id          = UUID()
        entity.date        = Date()
        entity.contentID   = contentID
        entity.duration    = 0
        entity.completedAt = Date()
        completedIDs.insert(contentID)
        persistence.save()
    }

    /// 학습 완료 취소 — 해당 콘텐츠의 학습 기록을 모두 삭제
    func unmarkCompleted(contentID: UUID) {
        let ctx = persistence.container.viewContext
        let req = StudyRecordEntity.fetchRequest()
        req.predicate = NSPredicate(format: "contentID == %@", contentID as CVarArg)
        for entity in (try? ctx.fetch(req)) ?? [] {
            ctx.delete(entity)
        }
        completedIDs.remove(contentID)
        persistence.save()
    }

    // MARK: - Private

    private func applyLocalState(to contents: [HistoryContent]) -> [HistoryContent] {
        contents.map { content in
            var c = content
            c.isBookmarked = bookmarkedIDs.contains(content.id)
            c.isCompleted  = completedIDs.contains(content.id)
            return c
        }
    }
}
