import SwiftUI

/// Simple screens behind the Profile menu rows (sample data, like the rest of the catalog).

struct SavedServicesView: View {
    var body: some View {
        let saved = ["13", "27", "3"].compactMap { MockData.provider($0) }
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(saved) { provider in
                    NavigationLink(value: Route.provider(provider.id)) {
                        SavedProviderRow(provider: provider)
                    }
                    .buttonStyle(PressableStyle())
                }
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("Saved Services")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SavedProviderRow: View {
    let provider: ServiceProvider

    var body: some View {
        let category = MockData.category(provider.category)
        HStack(spacing: 12) {
            Text(String(provider.name.prefix(1)))
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(category?.accent ?? Theme.cyan)
                .frame(width: 48, height: 48)
                .background(category?.light ?? Theme.chipBg, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(provider.name).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textDark)
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").font(.system(size: 11)).foregroundStyle(Theme.amber)
                    Text(String(format: "%.1f", provider.rating)).font(.system(size: 13)).foregroundStyle(Theme.textMuted)
                }
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color(hex: "#CBD5E1"))
        }
        .padding(12)
        .card(radius: 14)
    }
}

struct PaymentMethodsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CardRow(brand: "visa", last4: "4242", expiry: "08/28", isDefault: true)
                CardRow(brand: "mastercard", last4: "8810", expiry: "11/27", isDefault: false)
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill").foregroundStyle(Theme.cyan)
                    Text("Add payment method").font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.cyan)
                    Spacer()
                }
                .padding(16)
                .card()
            }
            .padding(16)
            Text("Cards are sample data. Real payments arrive with the live marketplace.")
                .font(.system(size: 13)).foregroundStyle(Theme.textMuted)
                .multilineTextAlignment(.center).padding(.horizontal, 24)
        }
        .background(Theme.background)
        .navigationTitle("Payment Methods")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct CardRow: View {
    let brand: String
    let last4: String
    let expiry: String
    let isDefault: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "creditcard.fill")
                .font(.system(size: 22)).foregroundStyle(Theme.cyan)
                .frame(width: 44, height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(brand.capitalized) •••• \(last4)")
                    .font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textDark)
                Text("Expires \(expiry)").font(.system(size: 13)).foregroundStyle(Theme.textMuted)
            }
            Spacer()
            if isDefault {
                Text("Default").font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.cyan)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color(hex: "#E0F2FE"), in: Capsule())
            }
        }
        .padding(14)
        .card()
    }
}

struct NotificationsView: View {
    private let items: [(String, String, String)] = [
        ("bell.fill", "Booking confirmed", "SXM Rides will pick you up today at 2:30 PM."),
        ("tag.fill", "Special offer", "20% off your next cleaning with Sparkle Squad this week."),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(items, id: \.1) { icon, title, body in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: icon)
                            .font(.system(size: 17)).foregroundStyle(Theme.cyan)
                            .frame(width: 38, height: 38)
                            .background(Color(hex: "#E0F2FE"), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(LocalizedStringKey(title)).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textDark)
                            Text(LocalizedStringKey(body)).font(.system(size: 14)).foregroundStyle(Theme.textMuted)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .card()
                }
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SavedAddressesView: View {
    private let addresses: [(String, String, String)] = [
        ("house.fill", "Home Address", "Rainbow Road 12, Cul-de-Sac"),
        ("bag.fill", "Work Address", "Front Street 44, Philipsburg"),
        ("suitcase.fill", "Other Address", "Maho Beach Resort, Villa 8"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(addresses, id: \.1) { icon, title, address in
                    HStack(spacing: 12) {
                        Image(systemName: icon)
                            .font(.system(size: 16)).foregroundStyle(Theme.cyan)
                            .frame(width: 38, height: 38)
                            .background(Color(hex: "#E0F2FE"), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(LocalizedStringKey(title)).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textDark)
                            Text(address).font(.system(size: 14)).foregroundStyle(Theme.textMuted)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .card()
                }
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("Saved Addresses")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct HelpView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Frequently Asked").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark)
                    ForEach([
                        "How do I book a provider?",
                        "How do I become a provider?",
                        "What does the $25 signup fee cover?",
                        "How do I delete my account and data?",
                    ], id: \.self) { question in
                        HStack {
                            Text(LocalizedStringKey(question)).font(.system(size: 14)).foregroundStyle(Theme.textBody)
                            Spacer()
                            Image(systemName: "chevron.down").font(.system(size: 12)).foregroundStyle(Theme.textMuted)
                        }
                        .padding(.vertical, 10)
                        Divider()
                    }
                }
                .padding(16)
                .card()

                Button {
                    if let url = URL(string: "mailto:\(Contact.deletionEmail)?subject=Help%20%26%20Support%20Request") { openURL(url) }
                } label: {
                    Label("Email us at \(Contact.deletionEmail)", systemImage: "envelope")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Theme.cyan, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(PressableStyle())
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("Help & Support")
        .navigationBarTitleDisplayMode(.inline)
    }
}
