import SwiftUI

struct FlashcardView: View {

    let contents: [HistoryContent]
    @StateObject private var vm: FlashcardViewModel

    init(contents: [HistoryContent]) {
        self.contents = contents
        _vm = StateObject(wrappedValue: FlashcardViewModel(contents: contents))
    }

    var body: some View {
        ZStack {
            Color.hmBackground.ignoresSafeArea()

            if vm.isDone {
                // 완료 화면
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.hmPrimary)
                    Text("학습 완료!")
                        .font(.title.bold())
                    Text("✅ 알겠음 \(vm.knownCount)개  ❓ 모름 \(vm.unknownCount)개")
                        .font(.body)
                        .foregroundColor(.hmTextSecond)
                    PrimaryButton(title: "모르는 카드 다시 보기") {
                        vm.reviewUnknown()
                    }
                    .padding(.horizontal, 40)
                }
            } else {
                VStack(spacing: 24) {
                    // 진행 표시
                    HStack {
                        Text("\(vm.currentIndex + 1) / \(vm.deck.count)")
                            .font(.caption)
                            .foregroundColor(.hmTextSecond)
                        Spacer()
                    }
                    .padding(.horizontal)

                    ProgressView(value: Double(vm.currentIndex), total: Double(vm.deck.count))
                        .tint(.hmPrimary)
                        .padding(.horizontal)

                    // 카드 (앞/뒤 플립)
                    FlashcardTile(content: vm.deck[vm.currentIndex], isFlipped: vm.isFlipped)
                        .onTapGesture { withAnimation(.spring()) { vm.flip() } }
                        .padding(.horizontal)

                    Text(vm.isFlipped ? "탭하여 앞면 보기" : "탭하여 뒷면 보기")
                        .font(.caption)
                        .foregroundColor(.hmTextSecond)

                    // 알겠음 / 모르겠음 버튼
                    if vm.isFlipped {
                        HStack(spacing: 20) {
                            Button {
                                vm.markUnknown()
                            } label: {
                                Label("모르겠음", systemImage: "xmark.circle")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.hmError.opacity(0.12))
                                    .foregroundColor(.hmError)
                                    .cornerRadius(14)
                            }
                            Button {
                                vm.markKnown()
                            } label: {
                                Label("알겠음", systemImage: "checkmark.circle")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.hmSuccess.opacity(0.12))
                                    .foregroundColor(.hmSuccess)
                                    .cornerRadius(14)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
        }
        .navigationTitle("플래시카드")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - FlashcardTile

private struct FlashcardTile: View {
    let content: HistoryContent
    let isFlipped: Bool

    var body: some View {
        ZStack {
            // 앞면
            VStack(spacing: 12) {
                EraTagView(era: content.era)
                Text(content.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.hmTextPrimary)
                if let year = content.yearLabel {
                    Text(year)
                        .font(.caption)
                        .foregroundColor(.hmTextSecond)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(32)
            .cardStyle()
            .opacity(isFlipped ? 0 : 1)
            .rotation3DEffect(.degrees(isFlipped ? -90 : 0), axis: (x: 0, y: 1, z: 0))

            // 뒷면
            VStack(alignment: .leading, spacing: 12) {
                Text(content.summary)
                    .font(.body)
                    .foregroundColor(.hmTextPrimary)
                    .lineSpacing(4)
                Divider()
                Text(content.detail)
                    .font(.caption)
                    .foregroundColor(.hmTextSecond)
                    .lineSpacing(3)
                    .lineLimit(6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .cardStyle()
            .opacity(isFlipped ? 1 : 0)
            .rotation3DEffect(.degrees(isFlipped ? 0 : 90), axis: (x: 0, y: 1, z: 0))
        }
        .frame(minHeight: 220)
    }
}
