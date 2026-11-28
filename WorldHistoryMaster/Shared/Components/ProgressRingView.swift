import SwiftUI

/// 홈 화면 상단의 오늘 학습 진행률 링 (Activity Ring 스타일)
struct ProgressRingView: View {

    let progress: Double    // 0.0 ~ 1.0
    let label: String       // 링 중앙 텍스트
    var ringWidth: CGFloat  = 14
    var size: CGFloat       = 120

    var body: some View {
        ZStack {
            // 배경 링
            Circle()
                .stroke(Color.hmPrimary.opacity(0.15), lineWidth: ringWidth)

            // 진행 링
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [Color.hmPrimary, Color.hmSecondary]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: ringWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: AppConstants.Animation.slow), value: progress)

            // 중앙 텍스트
            VStack(spacing: 2) {
                Text("\(Int(progress * 100))%")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(.hmTextPrimary)
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.hmTextSecond)
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    ProgressRingView(progress: 0.65, label: "오늘 학습")
        .padding()
        .background(Color.hmBackground)
}
