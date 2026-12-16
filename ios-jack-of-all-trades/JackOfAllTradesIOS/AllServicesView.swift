import SwiftUI

/// Every service category on the island, reached from the home screen's See All.
struct AllServicesView: View {
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(MockData.categories) { category in
                    NavigationLink(value: Route.category(category.id)) {
                        CategoryTile(category: category)
                    }
                    .buttonStyle(PressableStyle())
                }
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("All Services")
        .navigationBarTitleDisplayMode(.inline)
    }
}
