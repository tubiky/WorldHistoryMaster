import Foundation

/// 학습 콘텐츠 단위 (플래시카드 앞·뒷면, 상세 학습 페이지 모두 이 모델 사용)
struct HistoryContent: Identifiable, Codable, Hashable {

    let id: UUID
    let era: Era
    let theme: ContentTheme
    let title: String
    let summary: String      // 플래시카드 앞면 / 목록 한 줄 요약
    let detail: String       // 상세 학습 페이지 본문
    let year: Int?           // 대표 연도 (없으면 nil)
    let yearLabel: String?   // "1392년", "기원전 57년" 등 표시용 문자열
    let imageNames: [String] // Assets 내 이미지 이름 목록
    let tags: [String]
    let packageID: String?   // nil = 무료, 값 있으면 해당 패키지 구매 필요
    let relatedContentIDs: [UUID]

    // Core Data와 동기화되는 변경 가능 상태 (로컬 저장)
    var isBookmarked: Bool = false
    var isCompleted: Bool = false

    // MARK: - Codable CodingKeys (변경 가능 프로퍼티 제외)
    enum CodingKeys: String, CodingKey {
        case id, era, theme, title, summary, detail
        case year, yearLabel, imageNames, tags, packageID, relatedContentIDs
    }
}

// MARK: - ContentTheme

enum ContentTheme: String, CaseIterable, Codable, Identifiable {
    case dynasty     = "국가 & 제국"
    case politics    = "정치 & 사건"
    case war         = "전쟁"
    case diplomacy   = "조약 & 외교"
    case revolution  = "혁명 & 개혁"
    case institution = "제도 & 사회"
    case religion    = "종교 & 사상"
    case culture     = "문화 & 예술"
    case economy     = "경제 & 교류"
    case science     = "과학 & 기술"
    case person      = "인물"

    var id: String { rawValue }
}

// MARK: - Sample / Preview helpers

extension HistoryContent {
    static let preview = HistoryContent(
        id: UUID(),
        era: .revolution,
        theme: .revolution,
        title: "프랑스 혁명",
        summary: "1789년 바스티유 감옥 습격으로 시작된 프랑스 혁명은 절대 왕정을 무너뜨렸다.",
        detail: "1789년 삼부회 소집을 계기로 제3신분이 국민 의회를 결성하였고, 파리 민중이 바스티유 감옥을 습격하면서 혁명이 본격화되었다. 국민 의회는 인권 선언을 발표해 자유와 평등, 국민 주권을 선언하였다.",
        year: 1789,
        yearLabel: "1789년",
        imageNames: [],
        tags: ["프랑스 혁명", "인권 선언", "바스티유"],
        packageID: nil,
        relatedContentIDs: []
    )
}
