import SwiftUI

struct StudyDetailView: View {

    let content: HistoryContent
    @StateObject private var vm: StudyDetailViewModel
    @State private var showUncompleteConfirm = false

    init(content: HistoryContent) {
        self.content = content
        _vm = StateObject(wrappedValue: StudyDetailViewModel(content: content))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // 헤더: 시대 태그 + 연도
                HStack {
                    EraTagView(era: content.era)
                    if let year = content.yearLabel {
                        Text(year)
                            .font(.caption)
                            .foregroundColor(.hmTextSecond)
                    }
                    Spacer()
                }

                // 제목
                Text(content.title)
                    .font(.system(.title2, design: .default, weight: .bold))
                    .foregroundColor(.hmTextPrimary)

                // 이미지 (있을 때)
                if let first = content.imageNames.first, !first.isEmpty {
                    Image(first)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(AppConstants.Layout.cornerRadius)
                }

                // 요약
                Text(content.summary)
                    .font(.body.weight(.medium))
                    .foregroundColor(.hmTextPrimary)
                    .padding()
                    .background(Color.hmPrimary.opacity(0.08))
                    .cornerRadius(12)

                Divider()

                // 본문
                Text(content.detail)
                    .font(.body)
                    .foregroundColor(.hmTextPrimary)
                    .lineSpacing(6)

                // 태그
                if !content.tags.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(content.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.hmPrimary.opacity(0.1))
                                .foregroundColor(.hmPrimary)
                                .cornerRadius(10)
                        }
                    }
                }

                Divider()

                // 학습 완료 / 완료 취소 버튼
                if vm.isCompleted {
                    VStack(spacing: 10) {
                        Label("학습 완료됨", systemImage: "checkmark.circle.fill")
                            .font(.body.weight(.semibold))
                            .foregroundColor(.hmPrimary)
                            .fillWidth()
                        SecondaryButton(title: "완료 취소", icon: "arrow.uturn.backward") {
                            showUncompleteConfirm = true
                        }
                    }
                } else {
                    PrimaryButton(title: "학습 완료", icon: "checkmark.circle") {
                        vm.markCompleted()
                    }
                }
            }
            .padding(AppConstants.Layout.cardPadding)
        }
        .background(Color.hmBackground.ignoresSafeArea())
        .onAppear { vm.startTimer() }
        .onDisappear { vm.stopTimer() }
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "학습 완료를 취소할까요?",
            isPresented: $showUncompleteConfirm,
            titleVisibility: .visible
        ) {
            Button("완료 취소", role: .destructive) { vm.unmarkCompleted() }
            Button("닫기", role: .cancel) {}
        } message: {
            Text("이 항목의 학습 기록(학습 시간 포함)이 삭제됩니다.")
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    vm.toggleBookmark()
                } label: {
                    Image(systemName: vm.isBookmarked ? "star.fill" : "star")
                        .foregroundColor(vm.isBookmarked ? .hmSecondary : .gray)
                }
            }
        }
    }
}

// MARK: - FlowLayout (태그 줄바꿈)

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > maxWidth {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX; y += rowHeight + spacing; rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
