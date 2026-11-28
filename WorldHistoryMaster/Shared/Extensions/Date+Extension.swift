import Foundation

extension Date {

    /// "2024년 3월 1일" 형태
    var koreanDateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일"
        return formatter.string(from: self)
    }

    /// "오전 9:00" 형태
    var koreanTimeString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "a h:mm"
        return formatter.string(from: self)
    }

    /// 자정(00:00:00)으로 정규화
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    /// 오늘인지 확인
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    /// 어제인지 확인
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }

    /// 두 날짜 사이의 일수 차이
    func daysBetween(_ other: Date) -> Int {
        let cal = Calendar.current
        let from = cal.startOfDay(for: self)
        let to   = cal.startOfDay(for: other)
        return abs(cal.dateComponents([.day], from: from, to: to).day ?? 0)
    }

    /// 이번 주 월요일
    var startOfWeek: Date {
        let cal = Calendar.current
        var comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        comps.weekday = 2   // 월요일
        return cal.date(from: comps) ?? self
    }
}
