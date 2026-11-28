import Foundation
import CoreData

// MARK: - Protocol

protocol QuizRepositoryProtocol {
    func fetchQuestions(for mode: QuizMode, era: Era?) -> [QuizQuestion]
    func fetchWrongAnswers() -> [QuizQuestion]
    func saveResult(_ result: QuizResult)
    func fetchResults(for questionID: UUID) -> [QuizResult]
    func clearWrongAnswers()
}

// MARK: - Implementation

final class QuizRepository: QuizRepositoryProtocol {

    static let shared = QuizRepository()

    private let persistence = PersistenceController.shared

    /// JSON 번들에서 로드한 전체 퀴즈 문항 (한국어 원본)
    private var allQuestionsKo: [QuizQuestion] = {
        guard
            let url  = Bundle.main.url(forResource: "quiz_questions", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let list = try? JSONDecoder().decode([QuizQuestion].self, from: data)
        else { return [] }
        return list
    }()

    /// 영어 퀴즈 (근대·현대만 존재) — ID 기준 딕셔너리
    private var englishQuizMap: [UUID: QuizQuestion] = {
        guard
            let url  = Bundle.main.url(forResource: "quiz_questions_en", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let list = try? JSONDecoder().decode([QuizQuestion].self, from: data)
        else { return [:] }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0) })
    }()

    /// 현재 언어에 맞는 퀴즈 목록 반환
    private var allQuestions: [QuizQuestion] {
        let lang = UserDefaults.standard.string(forKey: "appLanguage") ?? "ko"
        if lang == "en" {
            return allQuestionsKo.map { englishQuizMap[$0.id] ?? $0 }
        }
        return allQuestionsKo
    }

    // MARK: - Fetch Questions

    /// JSON 번들에서 로드한 전체 콘텐츠 (era 매핑용)
    private var contentEraMap: [UUID: Era] = {
        guard
            let url  = Bundle.main.url(forResource: "world_history", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let list = try? JSONDecoder().decode([HistoryContent].self, from: data)
        else { return [:] }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0.era) })
    }()

    func fetchQuestions(for mode: QuizMode, era: Era? = nil) -> [QuizQuestion] {
        var pool: [QuizQuestion]
        if let era {
            pool = allQuestions.filter { contentEraMap[$0.contentID] == era }
        } else {
            pool = allQuestions
        }
        pool.shuffle()

        let count = mode.questionCount > 0
            ? min(mode.questionCount, pool.count)
            : pool.count

        return Array(pool.prefix(count))
    }

    func fetchWrongAnswers() -> [QuizQuestion] {
        let req = QuizResultEntity.fetchRequest()
        req.predicate = NSPredicate(format: "isCorrect == NO")
        guard let entities = try? persistence.container.viewContext.fetch(req) else { return [] }

        let wrongIDs = Set(entities.map(\.questionID))
        return allQuestions.filter { wrongIDs.contains($0.id) }
    }

    // MARK: - Save Results

    func saveResult(_ result: QuizResult) {
        let ctx = persistence.container.viewContext
        let entity = QuizResultEntity(context: ctx)
        entity.id          = result.id
        entity.questionID  = result.questionID
        entity.userAnswer  = result.userAnswer
        entity.isCorrect   = result.isCorrect
        entity.answeredAt  = result.answeredAt
        persistence.save()
    }

    func fetchResults(for questionID: UUID) -> [QuizResult] {
        let req = QuizResultEntity.fetchRequest()
        req.predicate = NSPredicate(format: "questionID == %@", questionID as CVarArg)
        req.sortDescriptors = [NSSortDescriptor(key: "answeredAt", ascending: false)]
        return (try? persistence.container.viewContext.fetch(req))?.map { $0.toDomain() } ?? []
    }

    func clearWrongAnswers() {
        let req = QuizResultEntity.fetchRequest()
        req.predicate = NSPredicate(format: "isCorrect == NO")
        guard let entities = try? persistence.container.viewContext.fetch(req) else { return }
        entities.forEach { persistence.container.viewContext.delete($0) }
        persistence.save()
    }
}
