import CoreData
import Foundation

/// Core Data: 학습 기록 엔티티
///
/// 대응 xcdatamodel 속성:
///   id (UUID), date (Date), contentID (UUID), duration (Double), completedAt (Date)
@objc(StudyRecordEntity)
public class StudyRecordEntity: NSManagedObject {}

extension StudyRecordEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<StudyRecordEntity> {
        NSFetchRequest<StudyRecordEntity>(entityName: "StudyRecordEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var date: Date
    @NSManaged public var contentID: UUID
    @NSManaged public var duration: Double
    @NSManaged public var completedAt: Date

    // MARK: - Domain 변환

    func toDomain() -> StudyRecord {
        StudyRecord(
            id: id,
            date: date,
            contentID: contentID,
            duration: duration,
            completedAt: completedAt
        )
    }
}
