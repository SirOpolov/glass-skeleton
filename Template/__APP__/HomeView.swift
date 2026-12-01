import SwiftUI
import GlassUI

/// The first tab of __APP__.
struct HomeView: View {
    var body: some View {
        NavigationStack {
            EmptyState("Nothing Here Yet", systemImage: "sparkles", message: "Start building __APP__ here.")
                .navigationTitle(brand.name)
        }
    }
}
