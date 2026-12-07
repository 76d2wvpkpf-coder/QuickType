import SwiftUI

@main
struct QuickTypeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                #if os(macOS)
                .frame(minWidth: 420, minHeight: 720)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 520, height: 820)
        #endif
    }
}
