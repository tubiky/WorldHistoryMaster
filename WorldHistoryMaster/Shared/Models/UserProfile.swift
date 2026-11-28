import Foundation

// MARK: - LearningGoal

enum LearningGoal: String, CaseIterable, Codable {
    case exam       = "시험 준비"
    case culture    = "교양"
    case children   = "어린이 학습"

    var dailyTargetMinutes: Int {
        switch self {
        case .exam:     return 30
        case .culture:  return 20
        case .children: return 10
        }
    }
}

// MARK: - UserProfile

struct UserProfile: Codable {

    var nickname: String
    var learningGoal: LearningGoal
    var dailyTargetMinutes: Int
    var reminderHour: Int    // 0~23
    var reminderMinute: Int  // 0~59
    var isReminderEnabled: Bool
    var joinedAt: Date

    // MARK: - Persistence

    static func load() -> UserProfile {
        guard
            let data = UserDefaults.standard.data(forKey: Keys.profile),
            let profile = try? JSONDecoder().decode(UserProfile.self, from: data)
        else {
            return .default
        }
        return profile
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Keys.profile)
        }
    }

    static var `default`: UserProfile {
        UserProfile(
            nickname: "학습자",
            learningGoal: .culture,
            dailyTargetMinutes: 20,
            reminderHour: 9,
            reminderMinute: 0,
            isReminderEnabled: false,
            joinedAt: Date()
        )
    }

    private enum Keys {
        static let profile = "userProfile"
    }
}

// MARK: - Badge

struct Badge: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let imageName: String
    let earnedAt: Date?

    var isEarned: Bool { earnedAt != nil }

    static let allBadges: [Badge] = [
        Badge(id: "first_quiz",   title: "첫 퀴즈",     description: "첫 번째 퀴즈를 완료했습니다.",    imageName: "badge_first_quiz",   earnedAt: nil),
        Badge(id: "streak_7",     title: "7일 연속",    description: "7일 연속 학습을 달성했습니다.",   imageName: "badge_streak_7",     earnedAt: nil),
        Badge(id: "streak_30",    title: "30일 연속",   description: "30일 연속 학습을 달성했습니다.",  imageName: "badge_streak_30",    earnedAt: nil),
        Badge(id: "all_europe",   title: "유럽 마스터", description: "유럽 세계 학습을 모두 완료했습니다.", imageName: "badge_europe",    earnedAt: nil),
        Badge(id: "perfect_quiz", title: "만점",        description: "퀴즈에서 100점을 받았습니다.",    imageName: "badge_perfect",      earnedAt: nil),
    ]
}
