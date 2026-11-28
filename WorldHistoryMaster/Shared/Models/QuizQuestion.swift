import Foundation

// MARK: - QuizType

enum QuizType: String, Codable, CaseIterable {
    case multipleChoice  // 4지선다
    case ox              // OX
    case yearGuess       // 연도 맞추기
    case fillBlank       // 빈칸 채우기
    case imageQuiz       // 이미지 보고 맞추기
}

// MARK: - Difficulty

enum Difficulty: String, Codable, CaseIterable {
    case easy, medium, hard

    var label: String {
        switch self {
        case .easy:   return "쉬움"
        case .medium: return "보통"
        case .hard:   return "어려움"
        }
    }
}

// MARK: - QuizQuestion

struct QuizQuestion: Identifiable, Codable, Hashable {

    let id: UUID
    let contentID: UUID          // 연관 HistoryContent
    let type: QuizType
    let question: String
    let options: [String]?       // 4지선다·빈칸 선택지 (OX·연도는 nil)
    let correctAnswer: String    // 정답 텍스트 or "O"/"X" or 연도 문자열
    let explanation: String      // 해설
    let difficulty: Difficulty
    let imageName: String?       // imageQuiz일 때 사용

    // MARK: - Helpers

    /// 정답 인덱스 (multipleChoice, fillBlank 전용)
    var correctIndex: Int? {
        options?.firstIndex(of: correctAnswer)
    }
}

// MARK: - QuizResult

struct QuizResult: Identifiable, Codable {
    let id: UUID
    let questionID: UUID
    let userAnswer: String
    let isCorrect: Bool
    let answeredAt: Date
}

// MARK: - QuizSession

/// 한 번의 퀴즈 세션 (오늘의 퀴즈, 모의고사 등)
struct QuizSession: Identifiable, Hashable {
    static func == (lhs: QuizSession, rhs: QuizSession) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    let id: UUID
    let mode: QuizMode
    let questions: [QuizQuestion]
    var results: [QuizResult] = []
    let startedAt: Date

    var score: Int { results.filter(\.isCorrect).count }
    var totalCount: Int { questions.count }
    var accuracy: Double {
        guard totalCount > 0 else { return 0 }
        return Double(score) / Double(totalCount)
    }
    var isFinished: Bool { results.count == totalCount }
}

// MARK: - QuizMode

enum QuizMode: String, CaseIterable {
    case daily        = "오늘의 퀴즈"
    case byEra        = "단원별 퀴즈"
    case mockExam     = "모의고사"
    case wrongAnswer  = "오답 복습"
    case random       = "랜덤 퀴즈"

    var questionCount: Int {
        switch self {
        case .daily:       return 10
        case .byEra:       return 15
        case .mockExam:    return 50
        case .wrongAnswer: return 0   // 동적 결정
        case .random:      return 20
        }
    }

    var timeLimitSeconds: Int? {
        switch self {
        case .mockExam: return 80 * 60  // 80분
        default:        return nil
        }
    }
}
