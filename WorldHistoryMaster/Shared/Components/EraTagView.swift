import SwiftUI

/// 시대를 나타내는 작은 태그 뷰
struct EraTagView: View {

    let era: Era
    var style: Style = .filled

    enum Style { case filled, outlined }

    var body: some View {
        Text(era.shortLabel)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundColor(style == .filled ? .white : era.color)
            .background(style == .filled ? era.color : era.color.opacity(0.12))
            .cornerRadius(10)
    }
}

#Preview {
    HStack {
        ForEach(Era.allCases) { era in
            EraTagView(era: era)
        }
    }
    .padding()
    .background(Color.hmBackground)
}
