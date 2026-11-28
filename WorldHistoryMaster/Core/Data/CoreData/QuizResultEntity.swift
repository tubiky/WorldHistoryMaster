import CoreData
import Foundation

/// Core Data: 퀴즈 결과 엔티티
///
/// 대응 xcdatamodel 속성:
///   id (UUID), questionID (UUID), userAnswer (String),
///   isCorrect (Bool), answeredAt (Date)
@objc(QuizResultEntity)
public class QuizResultEntity: NSManagedObject {}

extension QuizResultEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<QuizResultEntity> {
        NSFetchRequest<QuizResultEntity>(entityName: "QuizResultEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var questionID: UUID
    @NSManaged public var userAnswer: String
    @NSManaged public var isCorrect: Bool
    @NSManaged public var answeredAt: Date

    func toDomain() -> QuizResult {
        QuizResult(
            id: id,
            questionID: questionID,
            userAnswer: userAnswer,
            isCorrect: isCorrect,
            answeredAt: answeredAt
        )
    }
}
