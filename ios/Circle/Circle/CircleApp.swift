import SwiftUI

@main
struct CircleApp: App {
    @StateObject private var store = CircleStore.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }
}
