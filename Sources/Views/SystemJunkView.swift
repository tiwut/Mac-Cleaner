import SwiftUI

struct SystemJunkView: View {
    @StateObject private var viewModel = SystemJunkViewModel()

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                VStack(alignment: .leading) {
                    Text("System Junk")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Safely remove application caches and log files.")
                        .foregroundColor(.secondary)
                }
                Spacer()

                Button(action: {
                    if viewModel.isScanning {

                    } else {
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
                    ProgressView("Scanning your system...")
                    Spacer()
                }
            } else if viewModel.scanComplete {
                List {
                    Section(header: Text("Caches")) {
                        ForEach($viewModel.cacheItems) { $item in
                            ItemRowView(item: $item)
                        }
                    }
                    Section(header: Text("Logs")) {
                        ForEach($viewModel.logItems) { $item in
                            ItemRowView(item: $item)
                        }
                    }
                }
                .listStyle(.inset)


                HStack {
                    Text("Total space to free: \(SizeFormatter.format(bytes: viewModel.totalSize))")
                        .font(.headline)
                    Spacer()
                    Button("Clean Selected") {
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
                    Image(systemName: "trash.circle")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.secondary)
                        .padding()
                    Text("Click Scan to find system junk.")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }
}

struct ItemRowView: View {
    @Binding var item: ScannedItem

    var body: some View {
        HStack {
            Toggle("", isOn: $item.isSelected)
                .labelsHidden()

            Image(systemName: "doc")
                .foregroundColor(.blue)

            Text(item.name)

            Spacer()

            Text(SizeFormatter.format(bytes: item.size))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
