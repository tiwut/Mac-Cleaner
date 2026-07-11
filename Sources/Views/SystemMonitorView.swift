import SwiftUI

struct SystemMonitorView: View {
    @State private var uptime: TimeInterval = ProcessInfo.processInfo.systemUptime
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "chart.xyaxis.line")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.accentColor)
                .padding(.top, 40)
            
            Text("System Monitor")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            HStack(spacing: 40) {
                VStack {
                    Text("System Uptime")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text(formatUptime(uptime))
                        .font(.system(size: 24, weight: .semibold, design: .monospaced))
                }
                
                VStack {
                    Text("Active Processors")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text("\(ProcessInfo.processInfo.activeProcessorCount) Cores")
                        .font(.system(size: 24, weight: .semibold, design: .monospaced))
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(12)
            
            Spacer()
        }
        .frame(minWidth: 500, minHeight: 400)
        .onReceive(timer) { _ in
            uptime = ProcessInfo.processInfo.systemUptime
        }
    }
    
    private func formatUptime(_ time: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.day, .hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: time) ?? "0s"
    }
}
