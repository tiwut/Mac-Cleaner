import SwiftUI

struct DashboardView: View {
    @Binding var selection: NavigationItem?
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "macbook.and.iphone")
                .resizable()
                .scaledToFit()
                .frame(width: 150, height: 150)
                .foregroundColor(.accentColor)
                .padding(.top, 40)
            
            Text("Your Mac is looking good!")
                .font(.largeTitle)
                .fontWeight(.medium)
            
            Text("Keep your system optimized and free up space.")
                .foregroundColor(.secondary)
            
            HStack(spacing: 20) {
                DashboardCard(title: "System Caches", icon: "trash", color: .orange) {
                    selection = .userCache
                }
                
                DashboardCard(title: "Downloads Cleaner", icon: "doc.viewfinder", color: .purple) {
                    selection = .downloadsCleaner
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .frame(minWidth: 500, minHeight: 400)
    }
}

struct DashboardCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.headline)
            }
            .frame(width: 160, height: 140)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}
