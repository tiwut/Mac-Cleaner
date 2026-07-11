import SwiftUI

@main
struct MacCleanerApp: App {
    @State private var selection: NavigationItem? = .dashboard
    
    var body: some Scene {
        WindowGroup {
            NavigationSplitView {
                SidebarView(selection: $selection)
            } detail: {
                if let selection = selection {
                    switch selection {
                    case .dashboard:
                        DashboardView(selection: $selection)
                    case .userCache:
                        GenericScannerView(title: "User Cache", description: "Clean application caches in ~/Library/Caches", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches")]))
                    case .systemLogs:
                        GenericScannerView(title: "System Logs", description: "Clean logs in /Library/Logs", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [URL(fileURLWithPath: "/Library/Logs")]))
                    case .userLogs:
                        GenericScannerView(title: "User Logs", description: "Clean logs in ~/Library/Logs", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs")]))
                    case .xcodeDerivedData:
                        GenericScannerView(title: "Xcode Derived Data", description: "Clean Xcode build artifacts.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Developer/Xcode/DerivedData")]))
                    case .iosBackups:
                        GenericScannerView(title: "iOS Device Backups", description: "Remove old iPhone/iPad backups.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/MobileSync/Backup")]))
                    case .mailAttachments:
                        GenericScannerView(title: "Mail Attachments", description: "Clean Mail downloads.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Containers/com.apple.mail/Data/Library/Mail Downloads")]))
                    case .trashBins:
                        GenericScannerView(title: "Trash Bins", description: "Empty ~/.Trash.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".Trash")]))
                    case .browserHistory:
                        GenericScannerView(title: "Browser History & Cookies", description: "Clean Safari data.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Safari")]))
                    case .messageAttachments:
                        GenericScannerView(title: "Messages Attachments", description: "Clean old iMessage attachments.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Messages/Attachments")]))
                    case .appLeftovers:
                        GenericScannerView(title: "Application Leftovers", description: "Find orphaned preference files.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Preferences")]))
                    case .loginItems:
                        GenericScannerView(title: "Login Items", description: "View user startup items.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents")]))
                    case .launchAgents:
                        LaunchAgentsView()
                    case .ramFreer:
                        RAMFreerView()
                    case .systemMonitor:
                        SystemMonitorView()
                    case .downloadsCleaner:
                        GenericScannerView(title: "Downloads Cleaner", description: "Review and clean Downloads.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")]))
                    case .installerFinder:
                        GenericScannerView(title: "Installer Finder", description: "Find DMG and PKG files.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")], allowedExtensions: ["dmg", "pkg"]))
                    case .duplicateFinder:
                        DuplicateFinderView()
                    case .oldFiles:
                        OldFilesView()
                    case .appUninstaller:
                        AppUninstallerView()
                    case .extensionsManager:
                        GenericScannerView(title: "Extensions Manager", description: "View system extensions.", icon: selection.icon, viewModel: GenericScannerViewModel(targetURLs: [URL(fileURLWithPath: "/Library/Extensions")]))
                    }
                } else {
                    Text("Select an item from the sidebar")
                        .foregroundColor(.secondary)
                }
            }
            .navigationSplitViewStyle(.balanced)
            .frame(minWidth: 800, minHeight: 600)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            SidebarCommands()
        }
    }
}
