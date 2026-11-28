import SwiftUI

@main
struct JackOfAllTradesIOSApp: App {
    @State private var bookings = BookingsStore()
    @State private var providerStore = ProviderStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(bookings)
                .environment(providerStore)
        }
    }
}
