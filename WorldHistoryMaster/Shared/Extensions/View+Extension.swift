import SwiftUI

extension View {

    /// 카드 스타일 배경 + 그림자를 한 번에 적용
    func cardStyle(cornerRadius: CGFloat = AppConstants.Layout.cornerRadius) -> some View {
        self
            .background(Color.hmSurface)
            .cornerRadius(cornerRadius)
            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
    }

    /// Safe area를 포함한 전체 너비로 확장
    func fillWidth(alignment: Alignment = .center) -> some View {
        frame(maxWidth: .infinity, alignment: alignment)
    }

    /// 탭 했을 때 약간 스케일 피드백
    func pressEffect() -> some View {
        buttonStyle(PressEffectButtonStyle())
    }
}

// MARK: - PressEffectButtonStyle

struct PressEffectButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: AppConstants.Animation.fast), value: configuration.isPressed)
    }
}

// MARK: - Keyboard Dismiss on Tap Outside

extension View {

    /// 텍스트 입력창 밖을 터치하면 키보드를 내린다.
    /// 다른 버튼·목록·NavigationLink의 터치는 그대로 동작한다.
    func dismissKeyboardOnTapOutside() -> some View {
        background(KeyboardDismissTapInstaller().frame(width: 0, height: 0))
    }
}

/// SwiftUI의 TapGesture는 List 행의 터치를 가로채므로,
/// 윈도우에 `cancelsTouchesInView = false`인 UIKit 제스처를 붙여 터치를 방해하지 않게 한다.
private struct KeyboardDismissTapInstaller: UIViewRepresentable {

    func makeUIView(context: Context) -> InstallerView {
        let view = InstallerView()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: InstallerView, context: Context) {}

    static func dismantleUIView(_ uiView: InstallerView, coordinator: ()) {
        uiView.uninstall()
    }

    final class InstallerView: UIView, UIGestureRecognizerDelegate {

        private lazy var tap: UITapGestureRecognizer = {
            let gesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
            gesture.cancelsTouchesInView = false
            gesture.delegate = self
            return gesture
        }()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            uninstall()
            window?.addGestureRecognizer(tap)
        }

        func uninstall() {
            tap.view?.removeGestureRecognizer(tap)
        }

        @objc private func handleTap() {
            tap.view?.endEditing(true)
        }

        // 입력창 자체를 터치한 경우는 무시
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            var view = touch.view
            while let current = view {
                if current is UITextField || current is UITextView { return false }
                view = current.superview
            }
            return true
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            true
        }
    }
}
