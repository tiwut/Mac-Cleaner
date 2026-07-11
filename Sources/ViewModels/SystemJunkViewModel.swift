import Foundation
import Combine

class SystemJunkViewModel: ObservableObject {
    @Published var cacheItems: [ScannedItem] = []
    @Published var logItems: [ScannedItem] = []
    @Published var isScanning = false
    @Published var scanComplete = false
    
    var totalSize: Int64 {
        let selectedCaches = cacheItems.filter { $0.isSelected }.map { $0.size }.reduce(0, +)
        let selectedLogs = logItems.filter { $0.isSelected }.map { $0.size }.reduce(0, +)
        return selectedCaches + selectedLogs
    }
    
    func startScan() {
        isScanning = true
        scanComplete = false
        cacheItems.removeAll()
        logItems.removeAll()
        
        DispatchQueue.global(qos: .userInitiated).async {
            let fileManager = FileManager.default
            guard let libraryURL = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first else { return }
            let cachesURL = libraryURL.appendingPathComponent("Caches")
            let logsURL = libraryURL.appendingPathComponent("Logs")
            
            let scannedCaches = ScannerManager.shared.scanDirectory(url: cachesURL)
            let scannedLogs = ScannerManager.shared.scanDirectory(url: logsURL)
            
            DispatchQueue.main.async {
                self.cacheItems = scannedCaches
                self.logItems = scannedLogs
                self.isScanning = false
                self.scanComplete = true
            }
        }
    }
    
    func cleanSelectedItems() {
        let itemsToClean = cacheItems.filter { $0.isSelected } + logItems.filter { $0.isSelected }
        
        for item in itemsToClean {
            ScannerManager.shared.moveToTrash(item: item) { success in
                if success {
                    DispatchQueue.main.async {
                        self.cacheItems.removeAll { $0.id == item.id }
                        self.logItems.removeAll { $0.id == item.id }
                    }
                }
            }
        }
    }
}
