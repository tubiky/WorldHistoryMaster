import Foundation

enum AppConstants {

    // MARK: - UserDefaults Keys
    enum UDKey {
        static let onboarding       = "hasCompletedOnboarding"
        static let userProfile      = "userProfile"
        static let lastStudyDate    = "lastStudyDate"
        static let currentStreak    = "currentStreak"
        static let longestStreak    = "longestStreak"
    }

    // MARK: - Notification IDs
    enum NotificationID {
        static let dailyReminder    = "dailyStudyReminder"
        static let streakWarning    = "streakWarning"
        static let todayHistory     = "todayHistory"
        static let quizReady        = "quizReady"
    }

    // MARK: - Layout
    enum Layout {
        static let cornerRadius: CGFloat    = 16
        static let cardPadding: CGFloat     = 16
        static let sectionSpacing: CGFloat  = 24
        static let iconSize: CGFloat        = 28
    }

    // MARK: - Animation
    enum Animation {
        static let standard: Double = 0.3
        static let fast: Double     = 0.15
        static let slow: Double     = 0.5
    }

    // MARK: - Daily Quiz
    static let dailyQuizCount = 10
    static let mockExamCount  = 50
    static let mockExamTimeSeconds = 80 * 60
}
