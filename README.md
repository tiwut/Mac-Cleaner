# MacCleaner

A modern, native macOS utility application built using **Swift** and **SwiftUI** to optimize, clean, and monitor system performance.

## Features

MacCleaner offers a robust set of scanning, cleaning, and optimization tools organized into specific categories:

### 🧹 System Junk
- **User Cache**: Cleans application cache files in `~/Library/Caches` to free up space.
- **System & User Logs**: Removes unnecessary log files under `/Library/Logs` and `~/Library/Logs`.
- **Xcode Derived Data**: Cleans temporary Xcode build artifacts and indexing caches.
- **iOS Device Backups**: Removes old iPhone/iPad backup files stored locally.
- **Mail Attachments**: Cleans cached attachment downloads from the macOS Mail app.
- **Trash Bins**: Empties the current user's system Trash (`~/.Trash`).

### 🔒 Privacy & Security
- **Browser History & Cookies**: Safely clears Safari history, cookies, and website data cache.
- **Messages Attachments**: Finds and deletes large old attachments from the iMessage library.
- **Application Leftovers**: Scans for orphaned preference/plist files left behind by deleted apps.

### ⚡ Performance & Optimization
- **Login Items**: Reviews and manages applications registered to run at user login.
- **Launch Agents & Daemons**: Inspects background services configured to start automatically at boot.
- **RAM Freer**: Purges inactive memory to reclaim system RAM using macOS system tools (requires administrator authentication).
- **System Monitor**: Displays real-time details such as active CPU cores and system uptime.

### 📂 Large & Old Files
- **Downloads Cleaner**: Reviews and manages all files in the system `Downloads` directory.
- **Installer Finder**: Finds packages and disk images (`.dmg`, `.pkg`) that can be safely deleted.
- **Duplicate File Finder**: Detects duplicates in `Downloads` and `Documents` by comparing file size and metadata.
- **Old Files**: Identifies files older than 1 year to help reclaim archival storage.

### ⚙️ App Management
- **App Uninstaller**: Safely uninstalls applications along with their core files.
- **Extensions Manager**: Views installed system kernel and software extensions.

---

## Technical Stack & Architecture

- **Language**: Swift 5.10
- **Framework**: SwiftUI (using `NavigationSplitView` architecture)
- **Design Pattern**: MVVM (Model-View-ViewModel)
- **Deployment Target**: macOS 13.0+
- **Privilege Management**: Prompts system authentication using AppleScript (`osascript`) with administrator privileges for system-level operations (e.g. purging memory).

---

## File Structure

```
.
├── build_app.sh               # Executable build script
├── project.yml                # XcodeGen project configuration file
├── Info.plist                 # App bundle info properties
├── MacCleanerPro.entitlements # Security entitlements configuration
├── logo.png                   # High-resolution application icon source
└── Sources                    # Swift source code directory
    ├── MacCleanerApp.swift    # App entry point & navigation router
    ├── Models                 # Business models & scanning engines
    │   └── ScannerManager.swift
    ├── Utils                  # Formatters & utilities
    │   └── SizeFormatter.swift
    ├── ViewModels             # ViewModels holding UI state
    │   ├── GenericScannerViewModel.swift
    │   └── SystemJunkViewModel.swift
    └── Views                  # SwiftUI view components
        ├── AppUninstallerView.swift
        ├── DashboardView.swift
        ├── DuplicateFinderView.swift
        ├── FeaturePlaceholderView.swift
        ├── GenericScannerView.swift
        ├── LargeFilesView.swift
        ├── LaunchAgentsView.swift
        ├── OldFilesView.swift
        ├── RAMFreerView.swift
        ├── SidebarView.swift
        ├── SystemJunkView.swift
        └── SystemMonitorView.swift
```

---

## Compiling & Running

### Requirements
- **macOS 13.0** or newer
- **Xcode Command Line Tools** (for the Swift compiler `swiftc` and `codesign`)

### Build Command
Compile the app into a fully-packaged standalone `.app` bundle:
```bash
./build_app.sh
```

This compiles all Swift files, generates custom multi-resolution icon assets from `logo.png`, configures the `Info.plist`, and self-signs the application bundle using `codesign` with the specified local entitlements.

The resulting bundle `MacCleaner.app` will be created in the project root directory and can be launched directly.
