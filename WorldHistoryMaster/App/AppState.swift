import SwiftUI
import Combine

// MARK: - AppLanguage

enum AppLanguage: String, CaseIterable, Codable, Hashable {
    case korean = "ko"
    case english = "en"

    var displayName: String {
        switch self {
        case .korean:  return "한국어"
        case .english: return "English"
        }
    }
}

/// 앱 전역 상태 — 온보딩 완료 여부, 언어 설정, 현재 사용자 프로필을 관리합니다.
final class AppState: ObservableObject {

    // MARK: - Published

    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }

    @Published var userProfile: UserProfile

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Keys.language)
            ContentRepository.shared.setLanguage(language)
        }
    }

    // MARK: - Init

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: Keys.onboarding)
        self.userProfile = UserProfile.load()
        let saved = UserDefaults.standard.string(forKey: Keys.language) ?? AppLanguage.korean.rawValue
        self.language = AppLanguage(rawValue: saved) ?? .korean
    }

    // MARK: - Keys

    private enum Keys {
        static let onboarding = "hasCompletedOnboarding"
        static let language = "appLanguage"
    }
}
