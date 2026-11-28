import CoreData

/// Core Data 스택 싱글톤
final class PersistenceController {

    static let shared = PersistenceController()

    // Preview용 in-memory 컨테이너
    static let preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let ctx = controller.container.viewContext
        // 프리뷰용 샘플 데이터 삽입
        let record = StudyRecordEntity(context: ctx)
        record.id        = UUID()
        record.date      = Date()
        record.contentID = UUID()
        record.duration  = 600
        try? ctx.save()
        return controller
    }()

    let container: NSPersistentContainer

    private init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "WorldHistoryMaster")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error {
                // 프로덕션에서는 적절한 에러 처리 / 마이그레이션 로직 필요
                fatalError("Core Data 로드 실패: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Save

    func save() {
        let ctx = container.viewContext
        guard ctx.hasChanges else { return }
        do {
            try ctx.save()
        } catch {
            print("Core Data 저장 실패: \(error)")
        }
    }

    // MARK: - Background Task

    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        container.performBackgroundTask(block)
    }
}
