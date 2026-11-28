import CoreData
import Foundation

/// Core Data: 즐겨찾기 엔티티
///
/// 대응 xcdatamodel 속성:
///   contentID (UUID), savedAt (Date)
@objc(BookmarkEntity)
public class BookmarkEntity: NSManagedObject {}

extension BookmarkEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BookmarkEntity> {
        NSFetchRequest<BookmarkEntity>(entityName: "BookmarkEntity")
    }

    @NSManaged public var contentID: UUID
    @NSManaged public var savedAt: Date
}
