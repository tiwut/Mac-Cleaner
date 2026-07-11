import SwiftUI

class OldFilesViewModel: ObservableObject {
    @Published var items: [ScannedItem] = []
    @Published var isScanning = false
    @Published var scanComplete = false

    var totalSize: Int64 { items.filter { $0.isSelected }.map { $0.size }.reduce(0, +) }
    var allSelected: Bool { !items.isEmpty && items.allSatisfy { $0.isSelected } }
    func toggleSelectAll() {
        let newState = !allSelected
        for index in items.indices { items[index].isSelected = newState }
    }

    func startScan() {
        isScanning = true
        scanComplete = false
        items.removeAll()

        DispatchQueue.global(qos: .userInitiated).async {
            let fileManager = FileManager.default
            let downloadsURL = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
            let scanned = ScannerManager.shared.scanDirectory(url: downloadsURL)


            let oneYearAgo = Date().addingTimeInterval(-365 * 24 * 60 * 60)
            var oldItems: [ScannedItem] = []

            for item in scanned {
                do {
                    let values = try item.url.resourceValues(forKeys: [.contentModificationDateKey])
                    if let modDate = values.contentModificationDate, modDate < oneYearAgo {
                        oldItems.append(item)
                    }
                } catch {}
            }

            DispatchQueue.main.async {
                self.items = oldItems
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
                    DispatchQueue.main.async { self.items.removeAll { $0.id == item.id } }
                }
            }
        }
    }
}

struct OldFilesView: View {
    @StateObject private var viewModel = OldFilesViewModel()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "clock").resizable().scaledToFit().frame(width: 40, height: 40).foregroundColor(.accentColor).padding(.trailing, 10)
                VStack(alignment: .leading) {
                    Text("Old Files").font(.largeTitle).fontWeight(.bold)
                    Text("Find files in Downloads older than 1 year.").foregroundColor(.secondary)
                }
                Spacer()
                Button(viewModel.isScanning ? "Scanning..." : "Scan") {
                    if !viewModel.isScanning { viewModel.startScan() }
                }.disabled(viewModel.isScanning).controlSize(.large).buttonStyle(.borderedProminent)
            }.padding()
            Divider()

            if viewModel.isScanning {
                VStack { Spacer(); ProgressView("Finding old files..."); Spacer() }
            } else if viewModel.scanComplete {
                HStack {
                    Button(viewModel.allSelected ? "Deselect All" : "Select All") { viewModel.toggleSelectAll() }
                        .padding(.horizontal).padding(.top, 8)
                    Spacer()
                }
                List {
                    ForEach($viewModel.items) { $item in ItemRowView(item: $item) }
                }.listStyle(.inset)

                HStack {
                    Text("Total space to free: \(SizeFormatter.format(bytes: viewModel.totalSize))").font(.headline)
                    Spacer()
                    Button("Clean Selected") { viewModel.cleanSelectedItems() }
                        .buttonStyle(.borderedProminent).tint(.red).disabled(viewModel.totalSize == 0)
                }.padding().background(Color(NSColor.windowBackgroundColor))
            } else {
                VStack {
                    Spacer(); Image(systemName: "clock").resizable().frame(width: 80, height: 80).foregroundColor(.secondary).padding()
                    Text("Click Scan to find old files.").foregroundColor(.secondary); Spacer()
                }
            }
        }.frame(minWidth: 500, minHeight: 400)
    }
}
