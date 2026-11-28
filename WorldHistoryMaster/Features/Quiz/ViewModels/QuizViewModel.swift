import Foundation
import Combine

@MainActor
final class QuizViewModel: ObservableObject {

    @Published var currentSession: QuizSession? = nil
    @Published var questionIndex: Int = 0
    @Published var hasAnswered: Bool = false
    @Published var lastResult: QuizResult? = nil
    @Published var todayStats: QuizSession? = nil
    @Published var timeLeft: Int? = nil
    @Published var wrongAnswerCount: Int = 0

    private let quizRepo: QuizRepositoryProtocol = QuizRepository.shared
    private var timerTask: Task<Void, Never>?

    // MARK: - Computed

    var currentQuestion: QuizQuestion? {
        guard let session = currentSession,
              questionIndex < session.questions.count
        else { return nil }
        return session.questions[questionIndex]
    }

    var isLastQuestion: Bool {
        guard let session = currentSession else { return false }
        return questionIndex == session.questions.count - 1
    }

    var isSessionFinished: Bool {
        currentSession?.isFinished ?? false
    }

    // MARK: - Load

    func load() async {
        wrongAnswerCount = quizRepo.fetchWrongAnswers().count
    }

    // MARK: - Session

    func startSession(mode: QuizMode, era: Era? = nil) {
        let questions: [QuizQuestion]
        if mode == .wrongAnswer {
            questions = quizRepo.fetchWrongAnswers().shuffled()
        } else {
            questions = quizRepo.fetchQuestions(for: mode, era: era)
        }
        guard !questions.isEmpty else { return }

        currentSession = QuizSession(
            id: UUID(),
            mode: mode,
            questions: questions,
            startedAt: Date()
        )
        questionIndex = 0
        hasAnswered = false
        lastResult = nil
        timerTask?.cancel()
        timeLeft = nil

        if let limit = mode.timeLimitSeconds {
            timeLeft = limit
            startTimer()
        }
    }

    // MARK: - Answer

    func submitAnswer(_ answer: String, for question: QuizQuestion) {
        guard !hasAnswered else { return }
        let isCorrect = answer == question.correctAnswer
        let result = QuizResult(
            id: UUID(),
            questionID: question.id,
            userAnswer: answer,
            isCorrect: isCorrect,
            answeredAt: Date()
        )
        currentSession?.results.append(result)
        lastResult = result
        hasAnswered = true
        quizRepo.saveResult(result)
    }

    func nextQuestion() {
        guard let session = currentSession else { return }
        if questionIndex + 1 < session.questions.count {
            questionIndex += 1
            hasAnswered = false
            lastResult = nil
        }
        // isSessionFinished가 true면 결과 화면으로 전환됨
        if isSessionFinished {
            timerTask?.cancel()
            todayStats = currentSession
            wrongAnswerCount = quizRepo.fetchWrongAnswers().count
        }
    }

    func optionState(for option: String, correct: String) -> OptionState {
        guard hasAnswered else { return .normal }
        if option == correct              { return .correct }
        if option == lastResult?.userAnswer { return .wrong }
        return .disabled
    }

    // MARK: - Timer

    private func startTimer() {
        timerTask?.cancel()
        timerTask = Task {
            while let remaining = timeLeft, remaining > 0, !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if let t = timeLeft { timeLeft = t - 1 }
            }
            // 시간 초과 시 세션 강제 종료
            if let session = currentSession, !session.isFinished {
                todayStats = currentSession
            }
        }
    }
}

// OptionState 외부 공개 (QuizSessionView에서 사용)
enum OptionState { case normal, correct, wrong, disabled }
