import SwiftUI

struct QuizView: View {

    @StateObject private var vm = QuizViewModel()
    @State private var showEraSheet = false
    @State private var selectedEraForQuiz: Era? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Layout.sectionSpacing) {

                    // 퀴즈 모드 그리드
                    SectionHeaderView(title: "퀴즈 모드 선택")
                        .padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(QuizMode.allCases, id: \.self) { mode in
                            QuizModeCard(mode: mode, badge: mode == .wrongAnswer ? vm.wrongAnswerCount : nil) {
                                if mode == .byEra {
                                    showEraSheet = true
                                } else {
                                    vm.startSession(mode: mode, era: nil)
                                }
                            }
                            .disabled(mode == .wrongAnswer && vm.wrongAnswerCount == 0)
                            .opacity(mode == .wrongAnswer && vm.wrongAnswerCount == 0 ? 0.5 : 1)
                        }
                    }
                    .padding(.horizontal)

                    // 오늘의 통계
                    if let stats = vm.todayStats {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeaderView(title: "오늘의 퀴즈 통계")
                            HStack(spacing: 12) {
                                StatChip(label: "정답", value: "\(stats.score)개", color: .hmSuccess)
                                StatChip(label: "오답", value: "\(stats.totalCount - stats.score)개", color: .hmError)
                                StatChip(label: "정답률", value: "\(Int(stats.accuracy * 100))%", color: .hmPrimary)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(Color.hmBackground.ignoresSafeArea())
            .navigationTitle("퀴즈")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(item: $vm.currentSession) { session in
                QuizSessionView(session: session, vm: vm)
            }
            .sheet(isPresented: $showEraSheet) {
                EraSelectionSheet { era in
                    showEraSheet = false
                    vm.startSession(mode: .byEra, era: era)
                }
            }
        }
        .task { await vm.load() }
    }
}

// MARK: - EraSelectionSheet

private struct EraSelectionSheet: View {
    let onSelect: (Era) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Era.allCases) { era in
                    Button {
                        onSelect(era)
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(era.color)
                                .frame(width: 6, height: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(era.rawValue)
                                    .font(.body.weight(.medium))
                                    .foregroundColor(.hmTextPrimary)
                                Text(eraYearLabel(era))
                                    .font(.caption)
                                    .foregroundColor(.hmTextSecond)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("시대 선택")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func eraYearLabel(_ era: Era) -> String {
        let r = era.yearRange
        let start = r.lowerBound < 0 ? "기원전 \(abs(r.lowerBound))년" : "\(r.lowerBound)년"
        let end = "\(r.upperBound)년"
        return "\(start) ~ \(end)"
    }
}

// MARK: - QuizModeCard

private struct QuizModeCard: View {
    let mode: QuizMode
    var badge: Int? = nil
    let action: () -> Void

    private var icon: String {
        switch mode {
        case .daily:       return "sun.max.fill"
        case .byEra:       return "books.vertical.fill"
        case .mockExam:    return "doc.text.fill"
        case .wrongAnswer: return "arrow.triangle.2.circlepath"
        case .random:      return "shuffle"
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.hmPrimary)
                Text(mode.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.hmTextPrimary)
                if let badge, badge > 0 {
                    Text("\(badge)문항")
                        .font(.caption)
                        .foregroundColor(.hmError)
                } else if mode.questionCount > 0 {
                    Text("\(mode.questionCount)문항")
                        .font(.caption)
                        .foregroundColor(.hmTextSecond)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppConstants.Layout.cardPadding)
            .cardStyle()
        }
        .pressEffect()
    }
}

// MARK: - StatChip

private struct StatChip: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.headline.bold()).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.hmTextSecond)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.08))
        .cornerRadius(12)
    }
}
