import SwiftUI
import SwiftData
import LongownData

@main
struct LongownApp: App {
    @State private var container = Persistence.makeContainer()
    @State private var store = StoreManager()
    @State private var themeController = ThemeController()
    @State private var appModel: AppModel?

    var body: some Scene {
        WindowGroup {
            Group {
                if let appModel {
                    ContentView()
                        .environment(appModel)
                        .environment(store)
                        .environment(themeController)
                } else {
                    Text("Longown")
                }
            }
            .task {
                guard appModel == nil else { return }
                let repository = SwiftDataItemRepository(modelContainer: container)
                let model = AppModel(repository: repository)
                model.store = store
                appModel = model
                await model.load()
                await store.configure()
            }
            .onOpenURL { url in
                guard url.scheme == "longown", url.host == "add" else { return }
                appModel?.showingAdd = true
            }
        }
    }
}
