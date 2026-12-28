import AppKit
import SwiftUI

@main
struct YunyiApp: App {
    @NSApplicationDelegateAdaptor(YunyiAppDelegate.self) private var appDelegate
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup("云翼航空") {
            RootView()
                .environmentObject(store)
                .frame(minWidth: 1080, minHeight: 640)
        }
        .defaultSize(width: 1280, height: 760)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

final class YunyiAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            Self.fitMainWindow()
        }
    }

    static func fitMainWindow() {
        guard let window = NSApp.windows.first(where: { $0.isVisible && $0.title == "云翼航空" }) ?? NSApp.windows.first(where: \.isVisible),
              let visible = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame else { return }
        window.setFrameAutosaveName("")
        var frame = window.frame
        frame.size.width = min(max(frame.width, 1080), visible.width - 16)
        frame.size.height = min(frame.height, visible.height - 16)
        frame.origin.x = visible.minX + 8
        frame.origin.y = visible.minY + 8
        window.setFrame(frame, display: true)
    }
}
