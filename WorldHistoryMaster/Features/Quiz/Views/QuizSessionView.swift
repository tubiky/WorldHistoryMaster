import SwiftUI

struct QuizSessionView: View {

    let session: QuizSession
    @ObservedObject var vm: QuizViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var yearInput: String = ""

    var body: some View {
        ZStack {
            Color.hmBackground.ignoresSafeArea()

            if vm.isSessionFinished {
                QuizResultView(session: vm.currentSession ?? session, onRetry: {
                    vm.startSession(mode: session.mode)
                }, onDismiss: {
                    dismiss()
                })
                .transition(.opacity)
            } else {
                questionView
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("종료") { dismiss() }
                    .foregroundColor(.hmError)
            }
            ToolbarItem(placement: .principal) {
                if let timeLeft = vm.timeLeft {
                    Label("\(timeLeft / 60):\(String(format: "%02d", timeLeft % 60))",
                          systemImage: "timer")
                    .foregroundColor(timeLeft < 300 ? .hmError : .hmTextPrimary)
                    .font(.headline)
                }
            }
        }
    }

    @ViewBuilder
    private var questionView: some View {
        if let question = vm.currentQuestion {
            VStack(spacing: 0) {
                // 상단 진행 바
                ProgressView(value: Double(vm.questionIndex), total: Double(session.questions.count))
                    .tint(.hmPrimary)
                    .padding(.horizontal)
                    .padding(.top, 8)

                Text("\(vm.questionIndex + 1) / \(session.questions.count)")
                    .font(.caption)
                    .foregroundColor(.hmTextSecond)
                    .padding(.top, 4)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // 문제 유형 뱃지
                        QuizTypeBadge(type: question.type)

                        // 이미지 (imageQuiz)
                        if question.type == .imageQuiz, let img = question.imageName {
                            Image(img)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(12)
                        }

                        // 문제
                        Text(question.question)
                            .font(.system(.title3, design: .default, weight: .semibold))
                            .foregroundColor(.hmTextPrimary)
                            .lineSpacing(4)

                        // 선택지
                        if let options = question.options {
                            VStack(spacing: 10) {
                                ForEach(Array(options.enumerated()), id: \.offset) { idx, option in
                                    OptionButton(
                                        index: idx,
                                        text: option,
                                        state: vm.optionState(for: option, correct: question.correctAnswer)
                                    ) {
                                        vm.submitAnswer(option, for: question)
                                    }
                                }
                            }
                        } else if question.type == .ox {
                            HStack(spacing: 20) {
                                OXButton(label: "O", color: .hmSuccess) { vm.submitAnswer("O", for: question) }
                                OXButton(label: "X", color: .hmError)  { vm.submitAnswer("X", for: question) }
                            }
                        } else if question.type == .yearGuess {
                            YearInputView(yearInput: $yearInput, hasAnswered: vm.hasAnswered, correctAnswer: question.correctAnswer) {
                                vm.submitAnswer(yearInput.trimmingCharacters(in: .whitespaces), for: question)
                            }
                        }

                        // 해설 (답 제출 후)
                        if vm.hasAnswered, let result = vm.lastResult {
                            ExplanationView(isCorrect: result.isCorrect, explanation: question.explanation)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                    .padding()
                }

                // 다음 문제 버튼
                if vm.hasAnswered {
                    PrimaryButton(title: vm.isLastQuestion ? "결과 보기" : "다음 문제") {
                        yearInput = ""
                        vm.nextQuestion()
                    }
                    .padding()
                }
            }
        }
    }
}

// MARK: - Sub-views

private struct QuizTypeBadge: View {
    let type: QuizType
    var body: some View {
        Text(type == .ox ? "OX 퀴즈" : type == .multipleChoice ? "4지선다" : type.rawValue)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(Color.hmSecondary.opacity(0.15))
            .foregroundColor(.hmSecondary)
            .cornerRadius(8)
    }
}

private struct OptionButton: View {
    let index: Int
    let text: String
    let state: OptionState
    let action: () -> Void

    private var bgColor: Color {
        switch state {
        case .normal:   return Color.hmSurface
        case .correct:  return Color.hmSuccess.opacity(0.15)
        case .wrong:    return Color.hmError.opacity(0.15)
        case .disabled: return Color.hmSurface.opacity(0.6)
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(["①","②","③","④"][safe: index] ?? "")
                    .font(.headline).foregroundColor(.hmPrimary)
                Text(text)
                    .font(.body).foregroundColor(.hmTextPrimary)
                    .multilineTextAlignment(.leading)
                Spacer()
                if state == .correct { Image(systemName: "checkmark.circle.fill").foregroundColor(.hmSuccess) }
                if state == .wrong   { Image(systemName: "xmark.circle.fill").foregroundColor(.hmError) }
            }
            .padding()
            .background(bgColor)
            .cornerRadius(12)
        }
        .disabled(state == .disabled || state == .correct || state == .wrong)
    }
}

private struct OXButton: View {
    let label: String
    let color: Color
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 100)
                .background(color)
                .cornerRadius(16)
        }
    }
}

private struct YearInputView: View {
    @Binding var yearInput: String
    let hasAnswered: Bool
    let correctAnswer: String
    let onSubmit: () -> Void

    private var isCorrect: Bool { yearInput.trimmingCharacters(in: .whitespaces) == correctAnswer }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                TextField("연도 입력 (예: 1945)", text: $yearInput)
                    .keyboardType(.numberPad)
                    .font(.title3.weight(.medium))
                    .padding()
                    .background(Color.hmSurface)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(hasAnswered ? (isCorrect ? Color.hmSuccess : Color.hmError) : Color.hmPrimary.opacity(0.3), lineWidth: 2)
                    )
                    .disabled(hasAnswered)

                Button(action: onSubmit) {
                    Text("확인")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                        .background(yearInput.isEmpty || hasAnswered ? Color.gray : Color.hmPrimary)
                        .cornerRadius(12)
                }
                .disabled(yearInput.isEmpty || hasAnswered)
            }

            if hasAnswered && !isCorrect {
                Text("정답: \(correctAnswer)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.hmError)
            }
        }
    }
}

private struct ExplanationView: View {
    let isCorrect: Bool
    let explanation: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(isCorrect ? "정답입니다!" : "오답입니다",
                  systemImage: isCorrect ? "checkmark.seal.fill" : "xmark.seal.fill")
            .font(.headline)
            .foregroundColor(isCorrect ? .hmSuccess : .hmError)
            Text(explanation)
                .font(.body)
                .foregroundColor(.hmTextPrimary)
                .lineSpacing(4)
        }
        .padding()
        .background((isCorrect ? Color.hmSuccess : Color.hmError).opacity(0.08))
        .cornerRadius(12)
    }
}

// MARK: - Array safe subscript

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
