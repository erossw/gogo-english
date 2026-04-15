import SwiftData
import SwiftUI

@main
struct EnglishLevelUpApp: App {
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
        }
        .modelContainer(for: [
            UserProfileModel.self,
            LearningRecordModel.self,
            OwnedItemModel.self
        ])
    }
}
