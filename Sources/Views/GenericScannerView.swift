import SwiftUI

struct GenericScannerView: View {
    let title: String
    let description: String
    let icon: String

    @StateObject var viewModel: GenericScannerViewModel

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Image(systemName: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.accentColor)
                    .padding(.trailing, 10)

                VStack(alignment: .leading) {
                    Text(title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text(description)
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
                    ProgressView("Scanning \(title.lowercased())...")
                    Spacer()
                }
            } else if viewModel.scanComplete {
                HStack {
                    Button(action: {
                        viewModel.toggleSelectAll()
                    }) {
                        Text(viewModel.allSelected ? "Deselect All" : "Select All")
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    Spacer()
                }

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
                    Image(systemName: "magnifyingglass.circle")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.secondary)
                        .padding()
                    Text("Click Scan to find items.")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }
}
