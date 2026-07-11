import SwiftUI

class DuplicateFinderViewModel: ObservableObject {
    @Published var duplicates: [[ScannedItem]] = []
    @Published var isScanning = false
    @Published var scanComplete = false

    var totalSize: Int64 {
        duplicates.flatMap { $0 }.filter { $0.isSelected }.map { $0.size }.reduce(0, +)
    }

    func startScan() {
        isScanning = true
        scanComplete = false
        duplicates.removeAll()

        DispatchQueue.global(qos: .userInitiated).async {
            let fileManager = FileManager.default
            let downloadsURL = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
            let documentsURL = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Documents")

            var allItems: [ScannedItem] = []
            allItems.append(contentsOf: ScannerManager.shared.scanDirectory(url: downloadsURL))
            allItems.append(contentsOf: ScannerManager.shared.scanDirectory(url: documentsURL))


            let grouped = Dictionary(grouping: allItems, by: { $0.size })
            var duplicateGroups: [[ScannedItem]] = []

            for (_, items) in grouped where items.count > 1 {

                var group = items
                for i in 0..<group.count {
                    group[i].isSelected = (i != 0)
                }
                duplicateGroups.append(group)
            }

            DispatchQueue.main.async {
                self.duplicates = duplicateGroups
                self.isScanning = false
                self.scanComplete = true
            }
        }
    }

    func cleanSelectedItems() {
        let itemsToClean = duplicates.flatMap { $0 }.filter { $0.isSelected }

        for item in itemsToClean {
            ScannerManager.shared.moveToTrash(item: item) { success in
                if success {
                    DispatchQueue.main.async {
                        for i in 0..<self.duplicates.count {
                            self.duplicates[i].removeAll { $0.id == item.id }
                        }
                        self.duplicates.removeAll { $0.count < 2 }
                    }
                }
            }
        }
    }
}

struct DuplicateFinderView: View {
    @StateObject private var viewModel = DuplicateFinderViewModel()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "doc.on.doc")
                    .resizable().scaledToFit().frame(width: 40, height: 40)
                    .foregroundColor(.accentColor).padding(.trailing, 10)

                VStack(alignment: .leading) {
                    Text("Duplicate Finder")
                        .font(.largeTitle).fontWeight(.bold)
                    Text("Find and remove duplicate files in Downloads and Documents.")
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button(viewModel.isScanning ? "Scanning..." : "Scan") {
                    if !viewModel.isScanning { viewModel.startScan() }
                }.disabled(viewModel.isScanning).controlSize(.large).buttonStyle(.borderedProminent)
            }
            .padding()
            Divider()

            if viewModel.isScanning {
                VStack { Spacer(); ProgressView("Finding duplicates..."); Spacer() }
            } else if viewModel.scanComplete {
                List {
                    if viewModel.duplicates.isEmpty {
                        Text("No duplicates found.").foregroundColor(.secondary)
                    } else {
                        ForEach(0..<viewModel.duplicates.count, id: \.self) { index in
                            Section(header: Text("Duplicate Group \(index + 1) (\(SizeFormatter.format(bytes: viewModel.duplicates[index].first?.size ?? 0)))")) {
                                ForEach($viewModel.duplicates[index]) { $item in
                                    ItemRowView(item: $item)
                                }
                            }
                        }
                    }
                }.listStyle(.inset)

                HStack {
                    Text("Total space to free: \(SizeFormatter.format(bytes: viewModel.totalSize))")
                        .font(.headline)
                    Spacer()
                    Button("Clean Selected") { viewModel.cleanSelectedItems() }
                        .buttonStyle(.borderedProminent).tint(.red).disabled(viewModel.totalSize == 0)
                }.padding().background(Color(NSColor.windowBackgroundColor))
            } else {
                VStack {
                    Spacer()
                    Image(systemName: "magnifyingglass.circle").resizable().frame(width: 80, height: 80).foregroundColor(.secondary).padding()
                    Text("Click Scan to find duplicates.").foregroundColor(.secondary)
                    Spacer()
                }
            }
        }.frame(minWidth: 500, minHeight: 400)
    }
}
