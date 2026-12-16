import SwiftUI

struct ContentView: View {
    @State private var selection = 0
    /// "" follows the phone's language; "es" / "fr" / "en" force one.
    @AppStorage("appLanguage") private var appLanguage = "en"

    var body: some View {
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house.fill", value: 0) {
                TabStack { HomeView() }
            }
            Tab("Bookings", systemImage: "calendar", value: 1) {
                TabStack { BookingsView() }
            }
            Tab("Profile", systemImage: "person.fill", value: 2) {
                TabStack { ProfileView() }
            }
        }
        .tint(Theme.cyan)
        .environment(\.locale, appLanguage.isEmpty ? .current : Locale(identifier: appLanguage))
    }
}

/// A navigation stack that knows every app route.
private struct TabStack<Root: View>: View {
    @ViewBuilder let root: () -> Root

    var body: some View {
        NavigationStack {
            root()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .category(let id): CategoryView(categoryId: id)
                    case .provider(let id): ProviderDetailView(providerId: id)
                    case .register: ProviderRegisterView()
                    case .privacy: PrivacyView()
                    case .allServices: AllServicesView()
                    case .savedServices: SavedServicesView()
                    case .paymentMethods: PaymentMethodsView()
                    case .notifications: NotificationsView()
                    case .savedAddresses: SavedAddressesView()
                    case .help: HelpView()
                    }
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(BookingsStore())
        .environment(ProviderStore())
}
