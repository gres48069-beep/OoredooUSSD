import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            CodeListView()
                .tabItem {
                    Label("الرموز", systemImage: "list.bullet.rectangle")
                }

            FavoritesView()
                .tabItem {
                    Label("المفضلة", systemImage: "star.fill")
                }

            CustomCodesView()
                .tabItem {
                    Label("رموزي", systemImage: "plus.square.on.square")
                }

            AboutView()
                .tabItem {
                    Label("حول", systemImage: "info.circle")
                }
        }
    }
}
