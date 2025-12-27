import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var viewModel: HomeViewModel
    @EnvironmentObject private var networkMonitor: NetworkMonitor

    var body: some View {
        contentBody
    }

    @ViewBuilder
    private var contentBody: some View {
        if viewModel.items.isEmpty {
            emptyStateView
        } else {
            gridView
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var loadingView: some View {
        ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var gridView: some View {
        ScrollView {
            LazyVGrid(
                columns: adaptiveColumns(),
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

    private func adaptiveColumns() -> [GridItem] {
        let minSize: CGFloat = 100
        let maxSize: CGFloat = 120
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        let columns = isPad ? 4 : 3
        return Array(repeating: GridItem(.flexible(minimum: minSize, maximum: maxSize), spacing: 1), count: columns)
    }
}
