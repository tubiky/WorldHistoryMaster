import SwiftUI
import CoreData

@main
struct WorldHistoryMasterApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
        }
    }
}
