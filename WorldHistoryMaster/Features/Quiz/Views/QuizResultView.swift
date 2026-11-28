import SwiftUI

struct QuizResultView: View {

    let session: QuizSession
    var onRetry: (() -> Void)? = nil
    var onDismiss: (() -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {

                // 점수 링
                ProgressRingView(
                    progress: session.accuracy,
                    label: "정답률",
                    ringWidth: 18,
                    size: 160
                )
                .padding(.top, 32)

                // 점수 요약
                HStack(spacing: 16) {
                    ScorePill(label: "정답",  value: "\(session.score)",                   color: .hmSuccess)
                    ScorePill(label: "오답",  value: "\(session.totalCount - session.score)", color: .hmError)
                    ScorePill(label: "총 문항", value: "\(session.totalCount)",              color: .hmPrimary)
                }

                Divider()

                // 오답 해설 목록
                if session.results.contains(where: { !$0.isCorrect }) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("오답 해설")
                            .font(.headline)
                            .foregroundColor(.hmTextPrimary)
                        ForEach(session.results.filter { !$0.isCorrect }) { result in
                            if let q = session.questions.first(where: { $0.id == result.questionID }) {
                                WrongAnswerRow(question: q, userAnswer: result.userAnswer)
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // 버튼
                VStack(spacing: 12) {
                    if let retry = onRetry {
                        PrimaryButton(title: "다시 풀기", icon: "arrow.clockwise", action: retry)
                    }
                    if let dismiss = onDismiss {
                        SecondaryButton(title: "퀴즈 목록으로", action: dismiss)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .background(Color.hmBackground.ignoresSafeArea())
        .navigationTitle("결과")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }
}

private struct ScorePill: View {
    let label: String
    let value: String
    let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title2.bold()).foregroundColor(color)
            Text(label).font(.caption).foregroundColor(.hmTextSecond)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

private struct WrongAnswerRow: View {
    let question: QuizQuestion
    let userAnswer: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(question.question)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.hmTextPrimary)
            HStack {
                Label("내 답: \(userAnswer)", systemImage: "xmark.circle")
                    .font(.caption).foregroundColor(.hmError)
                Spacer()
                Label("정답: \(question.correctAnswer)", systemImage: "checkmark.circle")
                    .font(.caption).foregroundColor(.hmSuccess)
            }
            Text(question.explanation)
                .font(.caption)
                .foregroundColor(.hmTextSecond)
                .lineSpacing(3)
        }
        .padding()
        .background(Color.hmSurface)
        .cornerRadius(12)
    }
}
