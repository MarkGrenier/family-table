import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: CircleStore
    @State private var path: [UUID] = []

    var body: some View {
        NavigationStack(path: $path) {
            ClubListView(path: $path)
                .navigationDestination(for: UUID.self) { clubID in
                    ClubDetailView(clubID: clubID)
                }
        }
        .onOpenURL(perform: open)
        .onAppear {
            store.reloadFromDisk()
        }
    }

    private func open(_ url: URL) {
        guard let clubID = CircleDeepLink.clubID(from: url), store.club(id: clubID) != nil else { return }
        store.setFeaturedClub(clubID)
        path = [clubID]
    }
}
