import SwiftUI

/// 학습 콘텐츠 목록 카드 — 제목, 시대 태그, 완료/즐겨찾기 상태를 표시합니다.
struct ContentCardView: View {

    let content: HistoryContent
    var onBookmarkToggle: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // 왼쪽: 시대 색상 인디케이터
            RoundedRectangle(cornerRadius: 3)
                .fill(content.era.color)
                .frame(width: 4)
                .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 6) {
                // 시대 + 연도
                HStack {
                    EraTagView(era: content.era)
                    if let yearLabel = content.yearLabel {
                        Text(yearLabel)
                            .font(.caption2)
                            .foregroundColor(.hmTextSecond)
                    }
                    Spacer()
                    // 완료 뱃지
                    if content.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.hmSuccess)
                            .font(.caption)
                    }
                }

                // 제목
                Text(content.title)
                    .font(.system(.body, design: .default, weight: .semibold))
                    .foregroundColor(.hmTextPrimary)
                    .lineLimit(2)

                // 요약
                Text(content.summary)
                    .font(.caption)
                    .foregroundColor(.hmTextSecond)
                    .lineLimit(2)
            }

            // 즐겨찾기 버튼
            if let toggle = onBookmarkToggle {
                Button(action: toggle) {
                    Image(systemName: content.isBookmarked ? "star.fill" : "star")
                        .foregroundColor(content.isBookmarked ? .hmSecondary : .gray)
                        .font(.system(size: 18))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(AppConstants.Layout.cardPadding)
        .cardStyle()
    }
}

#Preview {
    ContentCardView(content: .preview)
        .padding()
        .background(Color.hmBackground)
}
