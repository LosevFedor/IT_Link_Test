// Views/DetailView.swift
import SwiftUI

struct DetailView: View {
    @EnvironmentObject private var homeViewModel: HomeViewModel
    let item: ImageItem

    @State private var isFullscreen = false
    @State private var shareURL: URL? = nil

    var body: some View {
        if let initialIndex = homeViewModel.validItems.firstIndex(where: { $0.id == item.id }) {
            contentView(for: initialIndex)
                .onAppear {
                    prepareShareURL()
                }
        } else {
            Text("Image not found")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func prepareShareURL() {
        guard shareURL == nil,
              let image = homeViewModel.getImage(for: item),
              let imageData = image.pngData() ?? image.jpegData(compressionQuality: 0.9) else { return }

        let fileName = "shared_image_\(UUID().uuidString).png"
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try? imageData.write(to: fileURL)
        shareURL = fileURL
    }

    @ViewBuilder
    private func contentView(for initialIndex: Int) -> some View {
        ZStack {
            TabView(selection: .constant(initialIndex)) {
                ForEach(Array(homeViewModel.validItems.enumerated()), id: \.element.id) { index, currentItem in
                    imageContentView(for: currentItem)
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        }
        .edgesIgnoringSafeArea(isFullscreen ? .all : [])
        .navigationBarHidden(isFullscreen)
        .statusBar(hidden: isFullscreen)
        .onTapGesture {
            withAnimation {
                isFullscreen.toggle()
            }
        }
        .toolbar {
            // Кнопка "Поделиться" в панели навигации
            ToolbarItem(placement: .navigationBarTrailing) {
                if let url = shareURL {
                    ShareLink(item: url) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func imageContentView(for item: ImageItem) -> some View {
        let state = homeViewModel.imageStates[item.id] ?? .idle

        if case .loaded(let image) = state {
            ZoomableScrollView {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }
        } else {
            ZoomableScrollView {
                Group {
                    if case .loading = state {
                        ProgressView()
                            .scaleEffect(1.5)
                    } else {
                        Image(systemName: "photo.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
