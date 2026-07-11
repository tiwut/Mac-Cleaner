import Foundation

struct ScannedItem: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    let name: String
    var size: Int64
    var isSelected: Bool = true
}

class ScannerManager {
    static let shared = ScannerManager()
    
    private init() {}
    
    func scanDirectory(url: URL) -> [ScannedItem] {
        var items: [ScannedItem] = []
        let fileManager = FileManager.default
        
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            return []
        }
        
        do {
            let contents = try fileManager.contentsOfDirectory(at: url, includingPropertiesForKeys: [.fileSizeKey])
            for fileURL in contents {
                let size = directorySize(url: fileURL)
                let item = ScannedItem(url: fileURL, name: fileURL.lastPathComponent, size: size)
                if size > 0 {
                    items.append(item)
                }
            }
        } catch {
            print("Error scanning directory: \(error)")
        }
        
        return items.sorted(by: { $0.size > $1.size })
    }
    
    func directorySize(url: URL) -> Int64 {
        var size: Int64 = 0
        let fileManager = FileManager.default
        
        var isDirectory: ObjCBool = false
        if fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory) {
            if isDirectory.boolValue {
                guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }
                for case let fileURL as URL in enumerator {
                    do {
                        let values = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                        if let fileSize = values.fileSize {
                            size += Int64(fileSize)
                        }
                    } catch {
                    }
                }
            } else {
                do {
                    let values = try url.resourceValues(forKeys: [.fileSizeKey])
                    if let fileSize = values.fileSize {
                        size += Int64(fileSize)
                    }
                } catch {
                    print("Error getting file size for \(url): \(error)")
                }
            }
        }
        return size
    }
    
    func moveToTrash(item: ScannedItem, completion: @escaping (Bool) -> Void) {
        let fileManager = FileManager.default
        do {
            var trashedURL: NSURL?
            try fileManager.trashItem(at: item.url, resultingItemURL: &trashedURL)
            completion(true)
        } catch {
            print("Error moving to trash: \(error)")
            completion(false)
        }
    }
}
