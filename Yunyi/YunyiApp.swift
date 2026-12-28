import SwiftUI

@main
struct YunyiApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup("云翼航空") {
            RootView()
                .environmentObject(store)
                .frame(minWidth: 1080, minHeight: 720)
        }
        .defaultSize(width: 1280, height: 820)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}
