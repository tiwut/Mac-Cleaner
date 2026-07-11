import SwiftUI

struct RAMFreerView: View {
    @State private var isPurging = false
    @State private var purgeResult: String?
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "memorychip")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.accentColor)
                .padding(.top, 40)
            
            Text("RAM Freer")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Purge inactive memory to free up RAM. Note: This requires administrative privileges.")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: purgeMemory) {
                if isPurging {
                    ProgressView()
                        .padding(.trailing, 5)
                    Text("Purging...")
                } else {
                    Text("Free Up RAM")
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isPurging)
            
            if let result = purgeResult {
                Text(result)
                    .foregroundColor(result.contains("failed") ? .red : .green)
                    .padding()
            }
            
            Spacer()
        }
        .frame(minWidth: 500, minHeight: 400)
    }
    
    private func purgeMemory() {
        isPurging = true
        purgeResult = nil
        
        DispatchQueue.global(qos: .userInitiated).async {
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            task.arguments = ["-e", "do shell script \"/usr/sbin/purge\" with administrator privileges"]
            
            do {
                try task.run()
                task.waitUntilExit()
                
                DispatchQueue.main.async {
                    if task.terminationStatus == 0 {
                        self.purgeResult = "Memory successfully purged!"
                    } else {
                        self.purgeResult = "Purge failed or cancelled."
                    }
                    self.isPurging = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.purgeResult = "Error running purge command."
                    self.isPurging = false
                }
            }
        }
    }
}
