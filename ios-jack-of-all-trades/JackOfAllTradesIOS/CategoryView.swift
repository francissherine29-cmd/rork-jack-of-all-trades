import SwiftUI

struct CategoryView: View {
    let categoryId: String
    @State private var selectedArea = ""
    @State private var selectedTime = ""

    var body: some View {
        if let category = MockData.category(categoryId) {
            content(category)
        } else {
            ContentUnavailableView("Category not found", systemImage: "questionmark.circle")
        }
    }

    private func content(_ category: ServiceCategory) -> some View {
        let providers = MockData.providers(in: category.id)
            .filter { selectedArea.isEmpty || $0.areas.contains(selectedArea) }
        let accent = category.accent

        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: category.icon)
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 72, height: 72)
                        .background(.white.opacity(0.2), in: Circle())
                    Text(LocalizedStringKey(category.name)).font(.system(size: 26, weight: .heavy)).foregroundStyle(.white)
                    Text(LocalizedStringKey(category.description)).font(.system(size: 15)).foregroundStyle(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 28)
                .background(accent.clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28)))

                VStack(alignment: .leading, spacing: 10) {
                    Text("Filter by Area").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
                        .padding(.horizontal, 16)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ChipButton(label: "All Areas", selected: selectedArea.isEmpty, color: accent) { selectedArea = "" }
                            ForEach(MockData.areas) { area in
                                ChipButton(label: area.name, selected: selectedArea == area.id, color: accent) { selectedArea = area.id }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    Text("Response Time").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
                        .padding(.horizontal, 16).padding(.top, 6)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ChipButton(label: "Any Time", selected: selectedTime.isEmpty, color: accent) { selectedTime = "" }
                            ForEach(MockData.arrivalTimes) { time in
                                ChipButton(label: time.name, selected: selectedTime == time.id, color: accent) { selectedTime = time.id }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 20)

                Text(providers.count == 1 ? LocalizedStringKey("1 provider available")
                                          : LocalizedStringKey("\(providers.count) providers available"))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.textMuted)
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .contentTransition(.numericText())

                if providers.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "person.crop.circle.badge.questionmark")
                            .font(.system(size: 40)).foregroundStyle(Theme.border)
                        Text("No providers found").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textDark)
                        Text("Try adjusting your filters or check back later")
                            .font(.system(size: 14)).foregroundStyle(Theme.textMuted).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(providers) { provider in
                            NavigationLink(value: Route.provider(provider.id)) {
                                ProviderCard(provider: provider, category: category)
                            }
                            .buttonStyle(PressableStyle())
                        }
                    }
                    .padding(16)
                }
            }
            .animation(.snappy, value: selectedArea)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .coloredNavBar(accent)
    }
}

private struct ProviderCard: View {
    let provider: ServiceProvider
    let category: ServiceCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Text(String(provider.name.prefix(1)))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(category.accent)
                    .frame(width: 56, height: 56)
                    .background(category.light, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(provider.name).font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.textDark)
                        Spacer()
                        if provider.isAvailable {
                            Text("Available")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Color(hex: "#15803D"))
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Color(hex: "#DCFCE7"), in: Capsule())
                        }
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill").font(.system(size: 12)).foregroundStyle(Theme.amber)
                        Text(String(format: "%.1f", provider.rating)).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
                        Text("(\(provider.reviews) reviews)").font(.system(size: 13)).foregroundStyle(Theme.textMuted)
                    }
                    Text("Typically responds in \(provider.responseTime)").font(.system(size: 12)).foregroundStyle(Theme.textMuted)
                }
            }
            HStack(spacing: 4) {
                Image(systemName: "mappin.and.ellipse").font(.system(size: 12)).foregroundStyle(Theme.textMuted)
                Text(provider.areas.prefix(3).map { MockData.areaName($0) }.joined(separator: ", ")
                     + (provider.areas.count > 3 ? " +\(provider.areas.count - 3)" : ""))
                    .font(.system(size: 13)).foregroundStyle(Theme.textBody).lineLimit(1)
            }
            Divider()
            HStack(spacing: 14) {
                if let eta = provider.eta {
                    Label(eta, systemImage: "clock").font(.system(size: 13, weight: .medium)).foregroundStyle(category.accent)
                }
                Text(provider.priceRange).font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.textDark)
                Spacer()
                Text("Book Now")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16).padding(.vertical, 9)
                    .background(category.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(16)
        .card()
    }
}
