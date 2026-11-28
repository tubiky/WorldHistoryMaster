import Foundation
import Combine

@MainActor
final class OnboardingViewModel: ObservableObject {

    @Published var currentPage: Int = 0
    @Published var nickname: String = ""
    @Published var selectedGoal: LearningGoal = .culture
    @Published var dailyTargetMinutes: Int = 20
    @Published var isSaving: Bool = false

    func complete(appState: AppState) {
        isSaving = true
        var profile = UserProfile.default
        profile.nickname            = nickname.isEmpty ? "학습자" : nickname
        profile.learningGoal        = selectedGoal
        profile.dailyTargetMinutes  = dailyTargetMinutes
        profile.save()

        appState.userProfile = profile
        appState.hasCompletedOnboarding = true
        isSaving = false
    }
}
