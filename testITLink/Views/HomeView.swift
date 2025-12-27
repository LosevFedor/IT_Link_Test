import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var viewModel: HomeViewModel
    @EnvironmentObject private var networkMonitor: NetworkMonitor

    var body: some View {
        GeometryReader { geometry in
            contentView(for: geometry.size.width)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @ViewBuilder
    private func contentView(for width: CGFloat) -> some View {
        if viewModel.items.isEmpty {
            emptyStateView
        } else {
            gridView(for: width)
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        if !networkMonitor.isConnected {
            noNetworkView
        } else {
            loadingView
        }
    }

    private var noNetworkView: some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.slash")
                .font(.largeTitle)
                .foregroundColor(.gray)
            Text("Нет сети")
                .font(.title3)
                .foregroundColor(.gray)
            Text("Подключитесь к интернету, чтобы загрузить изображения")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
        }
    }

    private var loadingView: some View {
        ProgressView()
    }

    private func gridView(for width: CGFloat) -> some View {
        ScrollView {
            LazyVGrid(
                columns: calculateColumns(for: width),
                alignment: .center, spacing: 1
            ) {
                ForEach(viewModel.items) { item in
                    let state = viewModel.imageStates[item.id] ?? .idle
                    if item.url != nil {
                        NavigationLink(destination: DetailView(item: item)) {
                            GridCellView(item: item, imageState: state)
                        }
                    } else {
                        GridCellView(item: item, imageState: .failed(.serverError(nil)))
                            .disabled(true)
                    }
                }
            }
            .padding(1)
        }
    }

    private func calculateColumns(for width: CGFloat) -> [GridItem] {
        let minSize: CGFloat = 100
        let maxSize: CGFloat = 120
        let safeWidth = max(width, minSize)
        let itemWidth = min(maxSize, max(minSize, safeWidth / 4))
        let columnsCount = Int(safeWidth / itemWidth)
        return Array(repeating: GridItem(.flexible(minimum: minSize, maximum: maxSize), spacing: 1), count: max(1, columnsCount))
    }
}
