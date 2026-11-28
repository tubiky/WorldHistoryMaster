import UserNotifications
import Foundation
import Combine

final class NotificationService: NSObject, UNUserNotificationCenterDelegate, ObservableObject {

    static let shared = NotificationService()

    private let center = UNUserNotificationCenter.current()

    private override init() { super.init() }

    // MARK: - Permission

    func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    // MARK: - Schedule

    /// 매일 학습 리마인더 등록
    func scheduleDailyReminder(hour: Int, minute: Int, nickname: String) {
        center.removePendingNotificationRequests(withIdentifiers: [AppConstants.NotificationID.dailyReminder])

        let content = UNMutableNotificationContent()
        content.title = "📚 오늘 학습 잊지 않으셨죠?"
        content.body  = "\(nickname)님, 오늘의 세계사 학습을 시작해 보세요!"
        content.sound = .default

        var comps = DateComponents()
        comps.hour   = hour
        comps.minute = minute
        let trigger  = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)

        center.add(UNNotificationRequest(
            identifier: AppConstants.NotificationID.dailyReminder,
            content: content,
            trigger: trigger
        ))
    }

    /// 스트릭 위기 알림 (당일 22:00 고정)
    func scheduleStreakWarning(streak: Int) {
        center.removePendingNotificationRequests(withIdentifiers: [AppConstants.NotificationID.streakWarning])
        guard streak > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "🔥 스트릭이 끊길 위기예요!"
        content.body  = "오늘 학습 안 하면 \(streak)일 스트릭이 끊겨요. 지금 바로 시작하세요!"
        content.sound = .defaultCritical

        var comps = DateComponents()
        comps.hour   = 22
        comps.minute = 0
        let trigger  = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)

        center.add(UNNotificationRequest(
            identifier: AppConstants.NotificationID.streakWarning,
            content: content,
            trigger: trigger
        ))
    }

    /// 오늘의 역사 알림 (매일 08:00)
    func scheduleTodayHistory() {
        let content = UNMutableNotificationContent()
        content.title = "📅 오늘의 역사"
        content.body  = "오늘과 관련된 역사적 사건을 확인해 보세요!"
        content.sound = .default

        var comps = DateComponents()
        comps.hour   = 8
        comps.minute = 0
        let trigger  = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)

        center.add(UNNotificationRequest(
            identifier: AppConstants.NotificationID.todayHistory,
            content: content,
            trigger: trigger
        ))
    }

    // MARK: - UNUserNotificationCenterDelegate

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
