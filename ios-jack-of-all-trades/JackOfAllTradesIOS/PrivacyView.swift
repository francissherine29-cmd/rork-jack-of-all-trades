import SwiftUI

struct PrivacyView: View {
    @Environment(\.openURL) private var openURL

    private let sections: [(String, String)] = [
        ("Data We Collect",
         "We collect your name, email address, phone number, and booking history. Service providers who register also submit verification documents (photo, ID or passport, and business license or work permit), which are used only for identity verification."),
        ("How We Use Your Data",
         "Your data is used to connect you with local service providers, process bookings, and verify provider identities. We never sell your personal information to third parties."),
        ("Location & Areas",
         "The app shows providers by the St. Maarten areas you select. We do not track your location in the background."),
        ("Data Storage & Offline Use",
         "Bookings and preferences are stored on your device so the app works offline. Changes made offline are marked as pending and synced when you reconnect."),
        ("Account & Data Deletion",
         "You may request permanent deletion of your account and all associated data at any time by emailing us. Requests are processed within 30 days."),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Last updated: September 2026").font(.system(size: 12)).foregroundStyle(Theme.textMuted)
                    .padding(.bottom, 4)
                ForEach(sections, id: \.0) { title, body in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(LocalizedStringKey(title)).font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark)
                        Text(LocalizedStringKey(body)).font(.system(size: 14)).foregroundStyle(Theme.textMuted).lineSpacing(3)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .card()
                }

                linkCard("at", "Request Account & Data Deletion", Color(hex: "#E0F2FE")) {
                    if let url = Contact.deletionMailURL(withBody: false) { openURL(url) }
                }
                linkCard("globe", "View Privacy Policy Online", Color(hex: "#E0F7FA")) {
                    openURL(Contact.policyURL)
                }

                Text("Questions? Contact \(Contact.deletionEmail)")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding(16)
            .padding(.bottom, 16)
        }
        .background(Theme.background)
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func linkCard(_ icon: String, _ title: String, _ bg: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundStyle(Theme.cyan)
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.cyan)
                Spacer()
                Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.cyan)
            }
            .padding(16)
            .background(bg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressableStyle())
    }
}
