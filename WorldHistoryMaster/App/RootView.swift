import SwiftUI

/// 온보딩 완료 여부에 따라 온보딩 또는 메인 탭 바를 보여주는 루트 뷰
struct RootView: View {

    @EnvironmentObject private var appState: AppState

    var body: some View {
        Group {
            if appState.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .animation(.easeInOut, value: appState.hasCompletedOnboarding)
    }
}
