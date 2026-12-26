import SwiftUI

@main
struct DetailersDilutionsApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                DiluteView()
                    .tabItem { Label("Dilute", systemImage: "drop.halffull") }
                ConvertView()
                    .tabItem { Label("Convert", systemImage: "arrow.left.arrow.right") }
            }
        }
    }
}
