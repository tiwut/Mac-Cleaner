import SwiftUI

struct FeaturePlaceholderView: View {
    let title: String
    let icon: String
    let description: String

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.accentColor)

            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(description)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button("Coming Soon") {

            }
            .buttonStyle(.borderedProminent)
            .disabled(true)
        }
        .frame(minWidth: 500, minHeight: 400)
    }
}
