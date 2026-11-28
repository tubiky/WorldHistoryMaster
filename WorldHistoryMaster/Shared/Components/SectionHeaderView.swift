import SwiftUI

/// 탭 내 섹션 헤더 — 제목 + 선택적 "더 보기" 버튼
struct SectionHeaderView: View {

    let title: String
    var seeAllAction: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.system(.headline, design: .default, weight: .bold))
                .foregroundColor(.hmTextPrimary)
            Spacer()
            if let action = seeAllAction {
                Button("더 보기", action: action)
                    .font(.subheadline)
                    .foregroundColor(.hmPrimary)
            }
        }
    }
}
