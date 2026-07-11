import SwiftUI

struct LaunchAgentsView: View {
    @StateObject private var viewModel = GenericScannerViewModel(targetURLs: [
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents"),
        URL(fileURLWithPath: "/Library/LaunchAgents"),
        URL(fileURLWithPath: "/Library/LaunchDaemons")
    ], allowedExtensions: ["plist"])
    
    var body: some View {
        GenericScannerView(
            title: "Launch Agents & Daemons",
            description: "View and manage background services that launch on startup.",
            icon: "gearshape.2",
            viewModel: viewModel
        )
    }
}
