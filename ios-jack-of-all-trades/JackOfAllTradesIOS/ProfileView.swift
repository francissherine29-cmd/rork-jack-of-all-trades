import SwiftUI

enum Contact {
    static let deletionEmail = "privacy@jumpstartsxm.com"
    static let policyURL = URL(string: "https://jack-of-all-trades.rork.app")!

    static func deletionMailURL(withBody: Bool) -> URL? {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = deletionEmail
        var items = [URLQueryItem(name: "subject", value: String(localized: "Account & Data Deletion Request"))]
        if withBody {
            items.append(URLQueryItem(name: "body", value: String(
                format: String(localized: "Hello,\n\nI would like to request the permanent deletion of my account and all associated data.\n\nAccount email: %@\nName: %@\n\nThank you."),
                "john.doe@email.com",
                "John Doe"
            )))
        }
        parts.queryItems = items
        return parts.url
    }
}

struct ProfileView: View {
    @Environment(ProviderStore.self) private var providerStore
    @Environment(\.openURL) private var openURL
    @State private var showLogoutInfo = false
    @AppStorage("appLanguage") private var appLanguage = "en"

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("Profile")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                    .padding(.bottom, 48)
                    .background(Theme.cyan.ignoresSafeArea(edges: .top))

                VStack(spacing: 16) {
                    profileCard.offset(y: -32).padding(.bottom, -32)
                    providerSection
                    stats
                    languageRow
                    menu
                    deletion
                    logout
                    Text("Version 1.0.0")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: "#94A3B8"))
                        .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
        }
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
        .alert("Log Out", isPresented: $showLogoutInfo) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Accounts are coming soon. Your bookings stay saved on this device.")
        }
    }

    private var profileCard: some View {
        HStack(spacing: 16) {
            Text("J")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 70, height: 70)
                .background(Theme.cyan, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("John Doe").font(.system(size: 20, weight: .bold)).foregroundStyle(Theme.textDark)
                Text("john.doe@email.com").font(.system(size: 14)).foregroundStyle(Theme.textMuted)
                HStack(spacing: 6) {
                    Image(systemName: "star.fill").font(.system(size: 11)).foregroundStyle(Theme.amber)
                    Text("Member since March 2026").font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.textMuted)
                }
                .padding(.top, 6)
            }
            Spacer(minLength: 0)
        }
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }

    @ViewBuilder
    private var providerSection: some View {
        if let app = providerStore.application, app.status == .approved || app.status == .pending {
            let approved = app.status == .approved
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "briefcase.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Theme.cyan)
                        .frame(width: 48, height: 48)
                        .background(Color(hex: "#E0F2FE"), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Provider Account").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark)
                        Label(approved ? LocalizedStringKey("Approved") : LocalizedStringKey("Pending Review"),
                              systemImage: approved ? "checkmark.circle.fill" : "hourglass")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(approved ? Theme.green : Theme.amber)
                    }
                    Spacer()
                }
                if approved {
                    Toggle("Available for bookings", isOn: Binding(
                        get: { app.isAvailable },
                        set: { _ in providerStore.toggleAvailability() }
                    ))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(hex: "#334155"))
                    .tint(Theme.cyan)
                } else {
                    Text("Your application is under review. We'll notify you once approved.")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textMuted)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(hex: "#FFFBEB"), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(16)
            .card()
        } else {
            NavigationLink(value: Route.register) {
                HStack(spacing: 12) {
                    Image(systemName: "briefcase.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(Theme.cyan, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Become a Provider").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark)
                        Text("Offer your services and earn money").font(.system(size: 13)).foregroundStyle(Theme.textMuted)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Theme.cyan)
                }
                .padding(16)
                .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.cyan, lineWidth: 2))
            }
            .buttonStyle(PressableStyle())
        }
    }

    private var stats: some View {
        HStack(spacing: 0) {
            stat("12", "Bookings")
            Rectangle().fill(Theme.border).frame(width: 1, height: 36)
            stat("4.9", "Rating")
            Rectangle().fill(Theme.border).frame(width: 1, height: 36)
            stat("3", "Favorites")
        }
        .padding(.vertical, 20)
        .card()
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 22, weight: .heavy)).foregroundStyle(Theme.cyan)
            Text(LocalizedStringKey(label)).font(.system(size: 12)).foregroundStyle(Theme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private var languageRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "globe")
                .font(.system(size: 16))
                .foregroundStyle(Theme.cyan)
                .frame(width: 36, height: 36)
                .background(Color(hex: "#E0F2FE"), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            Text("Language").font(.system(size: 15, weight: .medium)).foregroundStyle(Theme.textDark)
            Spacer()
            Picker("Language", selection: $appLanguage) {
                Text("English").tag("en")
                Text("Español").tag("es")
                Text("Français").tag("fr")
            }
            .pickerStyle(.menu)
            .tint(Theme.textMuted)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .card()
    }

    private var menu: some View {
        VStack(spacing: 0) {
            NavigationLink(value: Route.savedServices) { menuLabel("bookmark.fill", "Saved Services", badge: "3") }
                .buttonStyle(PressableStyle())
            Divider().padding(.leading, 60)
            NavigationLink(value: Route.paymentMethods) { menuLabel("creditcard.fill", "Payment Methods", badge: nil) }
                .buttonStyle(PressableStyle())
            Divider().padding(.leading, 60)
            NavigationLink(value: Route.notifications) { menuLabel("bell.fill", "Notifications", badge: "2") }
                .buttonStyle(PressableStyle())
            Divider().padding(.leading, 60)
            NavigationLink(value: Route.savedAddresses) { menuLabel("mappin.circle.fill", "Saved Addresses", badge: nil) }
                .buttonStyle(PressableStyle())
            Divider().padding(.leading, 60)
            NavigationLink(value: Route.privacy) {
                menuLabel("shield.fill", "Security & Privacy", badge: nil)
            }
            .buttonStyle(PressableStyle())
            Divider().padding(.leading, 60)
            NavigationLink(value: Route.help) { menuLabel("questionmark.circle.fill", "Help & Support", badge: nil) }
                .buttonStyle(PressableStyle())
        }
        .card()
    }

    private func menuLabel(_ icon: String, _ title: String, badge: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(Theme.cyan)
                .frame(width: 36, height: 36)
                .background(Color(hex: "#E0F2FE"), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            Text(LocalizedStringKey(title)).font(.system(size: 15, weight: .medium)).foregroundStyle(Theme.textDark)
            Spacer()
            if let badge {
                Text(badge)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(minWidth: 22, minHeight: 22)
                    .background(Theme.cyan, in: Capsule())
            }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color(hex: "#CBD5E1"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private var deletion: some View {
        Button {
            if let url = Contact.deletionMailURL(withBody: true) { openURL(url) }
        } label: {
            Label("Request Account & Data Deletion", systemImage: "trash")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.textBody)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(PressableStyle())
    }

    private var logout: some View {
        Button {
            showLogoutInfo = true
        } label: {
            Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color(hex: "#FEE2E2"), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(PressableStyle())
    }
}
