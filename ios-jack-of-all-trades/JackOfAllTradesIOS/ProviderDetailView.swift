import SwiftUI

struct ProviderDetailView: View {
    let providerId: String
    @Environment(BookingsStore.self) private var bookings
    @Environment(\.openURL) private var openURL
    @State private var isFavorite = false
    @State private var showMessageOptions = false
    @State private var bookedMessage: String?
    @State private var bookTrigger = 0

    var body: some View {
        if let provider = MockData.provider(providerId), let category = MockData.category(provider.category) {
            content(provider, category)
        } else {
            ContentUnavailableView("Provider not found", systemImage: "person.crop.circle.badge.xmark")
        }
    }

    private func content(_ provider: ServiceProvider, _ category: ServiceCategory) -> some View {
        let accent = category.accent
        let price = MockData.priceEstimate[provider.priceRange] ?? 50
        let greeting = "Hi \(provider.name), I found you on Jack of all Trades and I'm interested in your \(category.name.lowercased()) service."

        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                accent
                    .frame(height: 56)
                    .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 24, bottomTrailingRadius: 24))

                profileCard(provider, category)
                    .padding(.horizontal, 16)
                    .offset(y: -36)
                    .padding(.bottom, -36)

                quickInfo(provider, accent)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                section("About") {
                    Text(provider.description)
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.textBody)
                        .lineSpacing(5)
                }

                section("Service Areas") {
                    FlowLayout(spacing: 8) {
                        ForEach(provider.areas, id: \.self) { area in
                            Text(MockData.areaName(area))
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Theme.textBody)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(Theme.chipBg, in: Capsule())
                        }
                    }
                }

                if provider.isAvailable, let eta = provider.eta {
                    section("Availability") {
                        HStack(spacing: 12) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 22))
                                .foregroundStyle(accent)
                                .frame(width: 48, height: 48)
                                .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Available Now").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark)
                                Text("Can arrive in \(eta)").font(.system(size: 14, weight: .medium)).foregroundStyle(accent)
                            }
                            Spacer()
                        }
                        .padding(16)
                        .background(Color(hex: "#F0FDFA"), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                section("Trust & Safety") {
                    HStack(spacing: 12) {
                        trustBadge("checkmark.seal.fill", "Verified", Theme.green)
                        trustBadge("rosette", "Top Rated", Color(hex: "#3B82F6"))
                        trustBadge("calendar.badge.checkmark", "Reliable", Color(hex: "#8B5CF6"))
                    }
                }

                HStack(spacing: 12) {
                    Button {
                        showMessageOptions = true
                    } label: {
                        Label("Message", systemImage: "message.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(accent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(accent, lineWidth: 1.5))
                    }
                    .buttonStyle(PressableStyle())

                    Button {
                        let digits = provider.phone.filter { $0.isNumber || $0 == "+" }
                        if let url = URL(string: "tel:\(digits)") { openURL(url) }
                    } label: {
                        Label("Call", systemImage: "phone.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(accent, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(PressableStyle())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 24)
            }
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .coloredNavBar(accent)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isFavorite.toggle()
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavorite ? Color(hex: "#EF4444") : .white)
                        .symbolEffect(.bounce, value: isFavorite)
                }
                .sensoryFeedback(.impact(weight: .light), trigger: isFavorite)
                .accessibilityLabel(isFavorite ? "Unfavorite" : "Favorite")
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Starting from").font(.system(size: 12)).foregroundStyle(Theme.textMuted)
                    Text("$\(price)").font(.system(size: 22, weight: .heavy)).foregroundStyle(Theme.textDark)
                }
                Spacer()
                Button {
                    bookings.add(service: category.name, provider: provider.name, date: "Today", time: "ASAP", price: "$\(price)")
                    bookTrigger += 1
                    bookedMessage = "Booked \(provider.name). You'll find it under Bookings."
                } label: {
                    Text("Book Now")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32).padding(.vertical, 14)
                        .background(accent, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(PressableStyle())
                .sensoryFeedback(.success, trigger: bookTrigger)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.white)
            .overlay(alignment: .top) { Divider() }
        }
        .confirmationDialog("Message \(provider.name)", isPresented: $showMessageOptions, titleVisibility: .visible) {
            Button("WhatsApp") { openWhatsApp(greeting) }
            Button("Text message (SMS)") { openSMS(greeting) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("How would you like to send your message?")
        }
        .alert("Booking confirmed", isPresented: Binding(get: { bookedMessage != nil }, set: { if !$0 { bookedMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(bookedMessage ?? "")
        }
    }

    private func profileCard(_ provider: ServiceProvider, _ category: ServiceCategory) -> some View {
        HStack(spacing: 16) {
            Text(String(provider.name.prefix(1)))
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(category.accent)
                .frame(width: 80, height: 80)
                .background(Color(hex: "#E0F2FE"), in: Circle())
                .overlay(alignment: .bottomTrailing) {
                    if provider.isAvailable {
                        Circle().fill(Theme.green).frame(width: 16, height: 16)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                            .offset(x: -4, y: -4)
                    }
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(provider.name).font(.system(size: 20, weight: .heavy)).foregroundStyle(Theme.textDark)
                Text(category.name).font(.system(size: 14)).foregroundStyle(Theme.textMuted)
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill").font(.system(size: 11))
                        Text(String(format: "%.1f", provider.rating)).font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Theme.amber, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Text("(\(provider.reviews) reviews)").font(.system(size: 13)).foregroundStyle(Theme.textMuted)
                }
                .padding(.top, 4)
            }
            Spacer(minLength: 0)
        }
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }

    private func quickInfo(_ provider: ServiceProvider, _ accent: Color) -> some View {
        HStack(spacing: 0) {
            info("clock", provider.responseTime, "Response", accent)
            Rectangle().fill(Theme.border).frame(width: 1, height: 40)
            info("calendar", provider.eta ?? "N/A", "Arrival", accent)
            Rectangle().fill(Theme.border).frame(width: 1, height: 40)
            info("rosette", provider.priceRange, "Price Range", accent)
        }
        .padding(.vertical, 20)
        .card()
    }

    private func info(_ icon: String, _ value: String, _ label: String, _ accent: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 18)).foregroundStyle(accent)
            Text(value).font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark).lineLimit(1).minimumScaleFactor(0.7)
            Text(label).font(.system(size: 12)).foregroundStyle(Theme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textDark)
            content()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func trustBadge(_ icon: String, _ label: String, _ tint: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 15)).foregroundStyle(tint)
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.textBody).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8).padding(.vertical, 12)
        .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func encoded(_ text: String) -> String {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&=+?")
        return text.addingPercentEncoding(withAllowedCharacters: allowed) ?? text
    }

    private func openWhatsApp(_ text: String) {
        // wa.me opens WhatsApp when installed, otherwise WhatsApp's web page.
        if let url = URL(string: "https://wa.me/\(MockData.messageNumber)?text=\(encoded(text))") { openURL(url) }
    }

    private func openSMS(_ text: String) {
        if let url = URL(string: "sms:+\(MockData.messageNumber)&body=\(encoded(text))") { openURL(url) }
    }
}
