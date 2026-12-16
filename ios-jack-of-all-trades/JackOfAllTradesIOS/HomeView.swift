import SwiftUI

struct HomeView: View {
    @State private var query = ""
    @State private var selectedArea = ""
    @State private var selectedTime = ""
    @FocusState private var searchFocused: Bool

    private var trimmed: String { query.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                hero
                if trimmed.isEmpty {
                    filters
                    categoryGrid
                    topRated
                } else {
                    SearchResults(query: trimmed) { query = $0 }
                }
            }
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
        .animation(.snappy, value: trimmed.isEmpty)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Jack of all Trades")
                .font(.system(size: 30, weight: .heavy))
                .foregroundStyle(.white)
            Text("Find trusted local services across St. Maarten")
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.88))

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(Theme.textMuted)
                TextField("Try \"massage\", \"plumber\" or \"taxi\"", text: $query)
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .foregroundStyle(Theme.textDark)
                if !query.isEmpty {
                    Button {
                        query = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.textMuted)
                    }
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
            .padding(.top, 14)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Theme.cyan, Color(hex: "#0E7490")], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay(alignment: .topTrailing) {
                    Circle().fill(.white.opacity(0.08)).frame(width: 220).offset(x: 80, y: -90)
                }
                .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28))
                .ignoresSafeArea(edges: .top)
        )
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Select Area").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
                .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ChipButton(label: "All Areas", selected: selectedArea.isEmpty) { selectedArea = "" }
                    ForEach(MockData.areas) { area in
                        ChipButton(label: area.name, selected: selectedArea == area.id) { selectedArea = area.id }
                    }
                }
                .padding(.horizontal, 16)
            }
            Text("When do you need it?").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
                .padding(.horizontal, 16).padding(.top, 6)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ChipButton(label: "Anytime", selected: selectedTime.isEmpty) { selectedTime = "" }
                    ForEach(MockData.arrivalTimes) { time in
                        ChipButton(label: time.name, selected: selectedTime == time.id) { selectedTime = time.id }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.top, 20)
    }

    private var categoryGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Services").font(.system(size: 20, weight: .bold)).foregroundStyle(Theme.textDark)
                Spacer()
                NavigationLink(value: Route.allServices) {
                    Text("See All")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.cyan)
                }
                .buttonStyle(PressableStyle())
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(MockData.categories.prefix(6)) { category in
                    NavigationLink(value: Route.category(category.id)) {
                        CategoryTile(category: category)
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
    }

    private var topRated: some View {
        let top = MockData.providers.filter { $0.rating >= 4.8 }.sorted { $0.rating > $1.rating }.prefix(3)
        return VStack(alignment: .leading, spacing: 12) {
            Text("Top Rated").font(.system(size: 20, weight: .bold)).foregroundStyle(Theme.textDark)
                .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(top)) { provider in
                        NavigationLink(value: Route.provider(provider.id)) {
                            TopRatedCard(provider: provider)
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
        }
        .padding(.top, 28)
    }
}

struct CategoryTile: View {
    let category: ServiceCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: category.icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(category.accent)
                .frame(width: 48, height: 48)
                .background(category.light, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            Text(LocalizedStringKey(category.name))
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.textDark)
                .lineLimit(1)
            Text(LocalizedStringKey(category.description))
                .font(.system(size: 12))
                .foregroundStyle(Theme.textMuted)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

private struct TopRatedCard: View {
    let provider: ServiceProvider

    var body: some View {
        let category = MockData.category(provider.category)
        VStack(alignment: .leading, spacing: 8) {
            Text(String(provider.name.prefix(1)))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(category?.accent ?? Theme.cyan)
                .frame(width: 52, height: 52)
                .background(category?.light ?? Theme.chipBg, in: Circle())
            Text(provider.name).font(.system(size: 15, weight: .bold)).foregroundStyle(Theme.textDark).lineLimit(1)
            Text(LocalizedStringKey(category?.name ?? "")).font(.system(size: 12)).foregroundStyle(Theme.textMuted).lineLimit(1)
            HStack(spacing: 4) {
                Image(systemName: "star.fill").font(.system(size: 11)).foregroundStyle(Theme.amber)
                Text(String(format: "%.1f", provider.rating)).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textDark)
                Text("(\(provider.reviews))").font(.system(size: 12)).foregroundStyle(Theme.textMuted)
            }
        }
        .padding(14)
        .frame(width: 160, alignment: .leading)
        .card()
    }
}

private struct SearchResults: View {
    let query: String
    let onSuggestion: (String) -> Void

    var body: some View {
        let categories = MockData.searchCategories(query)
        let providers = MockData.searchProviders(query)

        VStack(alignment: .leading, spacing: 12) {
            if categories.isEmpty && providers.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 34))
                        .foregroundStyle(Theme.border)
                    Text("No results for \"\(query)\"").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark)
                    Text("Try a simpler word, like:").font(.system(size: 14)).foregroundStyle(Theme.textMuted)
                    FlowLayout(spacing: 8) {
                        ForEach(MockData.searchSuggestions, id: \.self) { s in
                            ChipButton(label: s, selected: false) { onSuggestion(s) }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 40)
            } else {
                if !categories.isEmpty {
                    Text("Services").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textDark)
                    ForEach(categories) { category in
                        NavigationLink(value: Route.category(category.id)) {
                            ResultRow(icon: category.icon, initial: nil, title: category.name, subtitle: category.description,
                                      accent: category.accent, light: category.light)
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
                if !providers.isEmpty {
                    Text("Providers").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textDark)
                        .padding(.top, 8)
                    ForEach(providers) { provider in
                        let category = MockData.category(provider.category)
                        NavigationLink(value: Route.provider(provider.id)) {
                            ResultRow(icon: nil, initial: String(provider.name.prefix(1)), title: provider.name,
                                      subtitle: "\(category?.name ?? "") • ★ \(String(format: "%.1f", provider.rating))",
                                      accent: category?.accent ?? Theme.cyan, light: category?.light ?? Theme.chipBg)
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)
    }
}

private struct ResultRow: View {
    let icon: String?
    let initial: String?
    let title: String
    let subtitle: String
    let accent: Color
    let light: Color

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let icon {
                    Image(systemName: icon).font(.system(size: 18, weight: .semibold))
                } else {
                    Text(initial ?? "").font(.system(size: 18, weight: .bold))
                }
            }
            .foregroundStyle(accent)
            .frame(width: 44, height: 44)
            .background(light, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textDark)
                Text(subtitle).font(.system(size: 13)).foregroundStyle(Theme.textMuted).lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textMuted)
        }
        .padding(12)
        .card(radius: 14)
    }
}
