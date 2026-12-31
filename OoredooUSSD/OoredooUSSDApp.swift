import SwiftUI

@main
struct OoredooUSSDApp: App {
    @StateObject private var store = USSDStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .accentColor(Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255))
        }
    }
}
