import SwiftUI

@main
struct SnowApp: App {
    @State private var settings = SnowSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(settings)
        }
    }
}
