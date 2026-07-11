import SwiftUI

enum NavigationItem: String, CaseIterable, Identifiable, Hashable {
    case dashboard = "Dashboard"


    case userCache = "User Cache"
    case systemLogs = "System Logs"
    case userLogs = "User Logs"
    case xcodeDerivedData = "Xcode Derived Data"
    case iosBackups = "iOS Device Backups"
    case mailAttachments = "Mail Attachments"
    case trashBins = "Trash Bins"


    case browserHistory = "Browser History & Cookies"
    case messageAttachments = "Messages Attachments"
    case appLeftovers = "Application Leftovers"


    case loginItems = "Login Items"
    case launchAgents = "Launch Agents & Daemons"
    case ramFreer = "RAM Freer"
    case systemMonitor = "System Monitor"


    case downloadsCleaner = "Downloads Cleaner"
    case installerFinder = "Installer Finder"
    case duplicateFinder = "Duplicate File Finder"
    case oldFiles = "Old Files"


    case appUninstaller = "App Uninstaller"
    case extensionsManager = "Extensions Manager"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dashboard: return "speedometer"
        case .userCache: return "cylinder.split.1x2"
        case .systemLogs, .userLogs: return "doc.text"
        case .xcodeDerivedData: return "hammer"
        case .iosBackups: return "iphone"
        case .mailAttachments: return "envelope"
        case .trashBins: return "trash"
        case .browserHistory: return "safari"
        case .messageAttachments: return "message"
        case .appLeftovers: return "puzzlepiece"
        case .loginItems: return "person.badge.key"
        case .launchAgents: return "gearshape.2"
        case .ramFreer: return "memorychip"
        case .systemMonitor: return "chart.xyaxis.line"
        case .downloadsCleaner: return "arrow.down.circle"
        case .installerFinder: return "shippingbox"
        case .duplicateFinder: return "doc.on.doc"
        case .oldFiles: return "clock"
        case .appUninstaller: return "app.badge.minus"
        case .extensionsManager: return "puzzlepiece.extension"
        }
    }
}

struct SidebarView: View {
    @Binding var selection: NavigationItem?

    var body: some View {
        List(selection: $selection) {
            NavigationLink(value: NavigationItem.dashboard) {
                Label(NavigationItem.dashboard.rawValue, systemImage: NavigationItem.dashboard.icon)
            }

            Section(header: Text("System Junk")) {
                sidebarLink(.userCache)
                sidebarLink(.systemLogs)
                sidebarLink(.userLogs)
                sidebarLink(.xcodeDerivedData)
                sidebarLink(.iosBackups)
                sidebarLink(.mailAttachments)
                sidebarLink(.trashBins)
            }

            Section(header: Text("Privacy & Security")) {
                sidebarLink(.browserHistory)
                sidebarLink(.messageAttachments)
                sidebarLink(.appLeftovers)
            }

            Section(header: Text("Performance & Optimization")) {
                sidebarLink(.loginItems)
                sidebarLink(.launchAgents)
                sidebarLink(.ramFreer)
                sidebarLink(.systemMonitor)
            }

            Section(header: Text("Large & Old Files")) {
                sidebarLink(.downloadsCleaner)
                sidebarLink(.installerFinder)
                sidebarLink(.duplicateFinder)
                sidebarLink(.oldFiles)
            }

            Section(header: Text("App Management")) {
                sidebarLink(.appUninstaller)
                sidebarLink(.extensionsManager)
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("MacCleaner")
    }

    private func sidebarLink(_ item: NavigationItem) -> some View {
        NavigationLink(value: item) {
            Label(item.rawValue, systemImage: item.icon)
        }
    }
}
