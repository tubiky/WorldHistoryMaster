import SwiftUI

/// 앱 전체에서 쓰는 기본 CTA 버튼
struct PrimaryButton: View {

    let title: String
    var icon: String? = nil
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                        .scaleEffect(0.8)
                } else {
                    if let icon {
                        Image(systemName: icon)
                    }
                    Text(title)
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color.hmPrimary)
            .foregroundColor(.white)
            .cornerRadius(AppConstants.Layout.cornerRadius)
        }
        .disabled(isLoading)
        .pressEffect()
    }
}

/// 보조 아웃라인 버튼
struct SecondaryButton: View {

    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.Layout.cornerRadius)
                    .stroke(Color.hmPrimary, lineWidth: 1.5)
            )
            .foregroundColor(.hmPrimary)
        }
        .pressEffect()
    }
}

#Preview {
    VStack(spacing: 12) {
        PrimaryButton(title: "학습 시작", icon: "book.fill") {}
        SecondaryButton(title: "나중에 하기") {}
        PrimaryButton(title: "로딩 중", isLoading: true) {}
    }
    .padding()
    .background(Color.hmBackground)
}
