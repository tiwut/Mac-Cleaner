import SwiftUI

class LargeFilesViewModel: ObservableObject {
    @Published var items: [ScannedItem] = []
    @Published var isScanning = false
    @Published var scanComplete = false

    var totalSize: Int64 {
        items.filter { $0.isSelected }.map { $0.size }.reduce(0, +)
    }

    func startScan() {
        isScanning = true
        scanComplete = false
        items.removeAll()

        DispatchQueue.global(qos: .userInitiated).async {
            let fileManager = FileManager.default
            let homeURL = fileManager.homeDirectoryForCurrentUser
            let downloadsURL = homeURL.appendingPathComponent("Downloads")


            let scanned = ScannerManager.shared.scanDirectory(url: downloadsURL)
            let largeFiles = scanned.filter { $0.size > 50 * 1024 * 1024 }

            DispatchQueue.main.async {
                self.items = largeFiles
                self.isScanning = false
                self.scanComplete = true
            }
        }
    }

    func cleanSelectedItems() {
        let itemsToClean = items.filter { $0.isSelected }

        for item in itemsToClean {
            ScannerManager.shared.moveToTrash(item: item) { success in
                if success {
                    DispatchQueue.main.async {
                        self.items.removeAll { $0.id == item.id }
                    }
                }
            }
        }
    }
}

struct LargeFilesView: View {
    @StateObject private var viewModel = LargeFilesViewModel()

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                VStack(alignment: .leading) {
                    Text("Large Files")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Review and safely remove large files in your Downloads folder (> 50MB).")
                        .foregroundColor(.secondary)
                }
                Spacer()

                Button(action: {
                    if !viewModel.isScanning {
                        viewModel.startScan()
                    }
                }) {
                    Text(viewModel.isScanning ? "Scanning..." : "Scan")
                }
                .disabled(viewModel.isScanning)
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
            }
            .padding()

            Divider()

            if viewModel.isScanning {
                VStack {
                    Spacer()
                    ProgressView("Finding large files...")
                    Spacer()
                }
            } else if viewModel.scanComplete {
                List {
                    ForEach($viewModel.items) { $item in
                        ItemRowView(item: $item)
                    }
                }
                .listStyle(.inset)

                HStack {
                    Text("Total space to free: \(SizeFormatter.format(bytes: viewModel.totalSize))")
                        .font(.headline)
                    Spacer()
                    Button("Move to Trash") {
                        viewModel.cleanSelectedItems()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .disabled(viewModel.totalSize == 0)
                }
                .padding()
                .background(Color(NSColor.windowBackgroundColor))
            } else {
                VStack {
                    Spacer()
                    Image(systemName: "magnifyingglass.circle")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.secondary)
                        .padding()
                    Text("Click Scan to find large files.")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }
}
