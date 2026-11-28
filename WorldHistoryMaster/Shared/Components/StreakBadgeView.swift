import SwiftUI

/// 🔥 N일 연속 학습 스트릭 뱃지
struct StreakBadgeView: View {

    let streak: Int
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Text("🔥")
                .font(compact ? .body : .title2)
            VStack(alignment: .leading, spacing: 0) {
                Text("\(streak)일")
                    .font(compact
                          ? .system(.caption, design: .rounded, weight: .bold)
                          : .system(.headline, design: .rounded, weight: .bold))
                    .foregroundColor(.hmTextPrimary)
                if !compact {
                    Text("연속 학습")
                        .font(.caption2)
                        .foregroundColor(.hmTextSecond)
                }
            }
        }
        .padding(.horizontal, compact ? 8 : 12)
        .padding(.vertical, compact ? 4 : 8)
        .background(Color.hmSecondary.opacity(0.15))
        .cornerRadius(AppConstants.Layout.cornerRadius / 2)
    }
}

#Preview {
    VStack {
        StreakBadgeView(streak: 7)
        StreakBadgeView(streak: 30, compact: true)
    }
    .padding()
    .background(Color.hmBackground)
}
