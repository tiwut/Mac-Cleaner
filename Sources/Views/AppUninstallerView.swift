import SwiftUI

struct AppUninstallerView: View {
    @StateObject private var viewModel = GenericScannerViewModel(targetURLs: [URL(fileURLWithPath: "/Applications")], allowedExtensions: ["app"])
    
    var body: some View {
        GenericScannerView(
            title: "App Uninstaller",
            description: "Safely remove applications and their associated data (Basic uninstallation).",
            icon: "app.badge.minus",
            viewModel: viewModel
        )
    }
}
