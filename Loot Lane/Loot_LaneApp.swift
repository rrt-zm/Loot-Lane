import SwiftUI
import SwiftData

@main
struct Loot_LaneApp: App {
    @State private var store: GameStore
    private let container: ModelContainer

    init() {
        let container: ModelContainer
        do {
            container = try ModelContainer(for: GameSaveRecord.self)
        } catch {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            container = try! ModelContainer(for: GameSaveRecord.self, configurations: config)
        }
        self.container = container
        let service = SaveService(context: container.mainContext)
        _store = State(initialValue: GameStore(saveService: service))
    }

    var body: some Scene {
        WindowGroup {
            LaunchRouterView()
                .environment(store)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
        }
        .modelContainer(container)
    }
}
