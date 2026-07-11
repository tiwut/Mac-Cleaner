import Foundation
import Combine

class GenericScannerViewModel: ObservableObject {
    @Published var items: [ScannedItem] = []
    @Published var isScanning = false
    @Published var scanComplete = false
    
    let targetURLs: [URL]
    let allowedExtensions: [String]?
    
    init(targetURLs: [URL], allowedExtensions: [String]? = nil) {
        self.targetURLs = targetURLs
        self.allowedExtensions = allowedExtensions
    }
    
    var totalSize: Int64 {
        items.filter { $0.isSelected }.map { $0.size }.reduce(0, +)
    }
    
    var allSelected: Bool {
        guard !items.isEmpty else { return false }
        return items.allSatisfy { $0.isSelected }
    }
    
    func toggleSelectAll() {
        let newState = !allSelected
        for index in items.indices {
            items[index].isSelected = newState
        }
    }
    
    func startScan() {
        isScanning = true
        scanComplete = false
        items.removeAll()
        
        DispatchQueue.global(qos: .userInitiated).async {
            var scannedItems: [ScannedItem] = []
            for url in self.targetURLs {
                let scanned = ScannerManager.shared.scanDirectory(url: url)
                if let exts = self.allowedExtensions {
                    scannedItems.append(contentsOf: scanned.filter { exts.contains($0.url.pathExtension.lowercased()) })
                } else {
                    scannedItems.append(contentsOf: scanned)
                }
            }
            
            DispatchQueue.main.async {
                self.items = scannedItems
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
