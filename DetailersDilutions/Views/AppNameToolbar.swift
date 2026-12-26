import SwiftUI

/// The app's name, shown at the top of each screen.
struct AppNameToolbar: ToolbarContent {
    var body: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("Detailer's Dilutions")
                .font(.headline)
                .foregroundStyle(Color.accentColor)
        }
    }
}
