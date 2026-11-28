import SwiftUI

/// 세계사 시대 구분 (고교 세계사 교과 흐름)
enum Era: String, CaseIterable, Codable, Identifiable {
    case civilization   = "문명의 발생"
    case ancientEmpires = "고대 제국"
    case eastAsia       = "동아시아 세계"
    case westSouthAsia  = "서아시아·인도 세계"
    case europe         = "유럽 세계"
    case revolution     = "근대 혁명과 국민 국가"
    case imperialism    = "제국주의와 세계 대전"
    case contemporary   = "현대 세계"

    var id: String { rawValue }

    /// 타임라인 표시용 대표 연도 범위
    var yearRange: ClosedRange<Int> {
        switch self {
        case .civilization:   return (-3500)...(-1000)
        case .ancientEmpires: return (-1000)...476
        case .eastAsia:       return 220...1840
        case .westSouthAsia:  return 570...1857
        case .europe:         return 476...1648
        case .revolution:     return 1640...1871
        case .imperialism:    return 1870...1945
        case .contemporary:   return 1945...2025
        }
    }

    /// 시대별 대표 색상
    var color: Color {
        switch self {
        case .civilization:   return Color("EraCivilization")
        case .ancientEmpires: return Color("EraAncientEmpires")
        case .eastAsia:       return Color("EraEastAsia")
        case .westSouthAsia:  return Color("EraWestSouthAsia")
        case .europe:         return Color("EraEurope")
        case .revolution:     return Color("EraRevolution")
        case .imperialism:    return Color("EraImperialism")
        case .contemporary:   return Color("EraContemporary")
        }
    }

    /// 짧은 레이블 (필터 버튼용)
    var shortLabel: String {
        switch self {
        case .civilization:   return "문명"
        case .ancientEmpires: return "고대"
        case .eastAsia:       return "동아시아"
        case .westSouthAsia:  return "서·남아"
        case .europe:         return "유럽"
        case .revolution:     return "근대"
        case .imperialism:    return "제국·대전"
        case .contemporary:   return "현대"
        }
    }
}
