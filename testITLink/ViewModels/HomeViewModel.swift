import SwiftUI
import Combine
import Foundation

enum LoadState {
    case idle
    case loadingList
    case loaded
    case failed
}


@MainActor
final class HomeViewModel: ObservableObject {
    
    @Published var items: [ImageItem] = []
    @Published var imageStates: [UUID: ImageState] = [:]
    @Published var loadState: LoadState = .idle


    private let configService: ConfigService
    private let imageLoader: ImageLoaderService
    private let fileCache: FileCacheService
    private let networkService: NetworkService
    private let networkMonitor: NetworkMonitor

    private var failedItems: [ImageItem] = []
    private var networkMonitorCancellable: AnyCancellable?

    var validItems: [ImageItem] {
        items.compactMap { $0.url != nil ? $0 : nil }
    }
    
    init(
        configService: ConfigService,
        imageLoader: ImageLoaderService,
        fileCache: FileCacheService,
        networkService: NetworkService,
        networkMonitor: NetworkMonitor
    ) {
        self.configService = configService
        self.imageLoader = imageLoader
        self.fileCache = fileCache
        self.networkService = networkService
        self.networkMonitor = networkMonitor
        
        Task {
            await loadItemsIfNeeded()
        }
        
        networkMonitorCancellable = networkMonitor.$isConnected
            .dropFirst()
            .sink { [weak self] isConnected in
                guard let self else { return }
                
                if isConnected {
                    Task {
                        await self.retryFailedImages()
                        
                        if self.items.isEmpty && !self.configService.hasCachedImageList {
                            print("🔄 Сеть восстановлена — загружаем список изображений")
                            await self.loadItemsIfNeeded()
                        }
                    }
                }
            }
    }
    private func retryFailedImages() async {
        guard !failedItems.isEmpty else { return }
        
        let itemsToRetry = failedItems
        failedItems.removeAll()
        
        for item in itemsToRetry {
            await loadImage(for: item, isRetry: true)
        }
    }
    
    func loadItemsIfNeeded() async {        
        loadState = .loadingList
        
        if configService.hasCachedImageList {
            await loadFromCache()
        } else {
            await loadFromRemote()
        }
    }

    private func loadFromCache() async {
        do {
            let urls: [String] = try await fileCache.load([String].self, forKey: "imageUrls")
            let items = urls.map { ImageItem(rawString: $0, url: URL(string: $0)) }
            await MainActor.run {
                self.items = items
                configService.hasCachedImageList = true
                preloadImages()
            }
        } catch {
            await loadFromRemote()
        }
    }

    private func loadFromRemote() async {
        let remoteURL = URL(string: "https://it-link.ru/test/images.txt")!

        do {
            let data = try await networkService.fetchData(from: remoteURL)
            let text = String(decoding: data, as: UTF8.self)

            let lines = text.split(separator: "\n").map(String.init)

            var validURLs: [String] = []
            var invalidLines: [String] = []

            for line in lines {
                let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty, isValidImageURL(trimmed) else {
                    invalidLines.append(trimmed)
                    continue
                }
                validURLs.append(trimmed)
            }

            if !invalidLines.isEmpty {
                print("Невалидные строки: \(invalidLines)")
            }

            let invalidItems = invalidLines.map { ImageItem(rawString: $0, url: nil) }
            let validItems = validURLs.map { ImageItem(rawString: $0, url: URL(string: $0)) }
            let allItems = validItems + invalidItems

            try? await fileCache.save(validURLs, forKey: "imageUrls")

            await MainActor.run {
                self.items = allItems
                configService.hasCachedImageList = true
                preloadImages()
            }

        } catch let error as URLError where error.code == .notConnectedToInternet {
            print("🔌 Нет сети при загрузке списка")
            await MainActor.run {
                loadState = .failed
                // Не очищаем items — но они и так пустые
            }
        } catch {
            print("❌ Ошибка загрузки списка: \(error)")
        }
    }

    private func isValidImageURL(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString),
              (url.scheme == "http" || url.scheme == "https") else {
            return false
        }
        
        // Исключаем 404-страницы Google
        if urlString.contains("gstatic.com/404") {
            return false
        }
        
        return true
    }

//    private func preloadImages() {
//        for item in items where item.url != nil {
//            // Устанавливаем состояние в .loading
//            DispatchQueue.main.async {
//                self.imageStates[item.id] = .loading
//            }
//
//            Task {
//                let image = await imageLoader.loadImage(from: item.url!, for: item)
//                await MainActor.run {
//                    if let image {
//                        self.imageStates[item.id] = .loaded(image)
//                    } else {
//                        self.imageStates[item.id] = .failed(nil)
//                    }
//                }
//            }
//        }
//    }

    private func preloadImages() {
        for item in items where item.url != nil {
            Task { await loadImage(for: item, isRetry: false) }
        }
    }

    private func loadImage(for item: ImageItem, isRetry: Bool) async {
        if !isRetry {
            await MainActor.run {
                imageStates[item.id] = .loading
            }
        }
        
        let image = await imageLoader.loadImage(from: item.url!, for: item)
        
        await MainActor.run {
            if let image {
                imageStates[item.id] = .loaded(image)
            } else {
                let error: ImageLoadError = networkMonitor.isConnected
                    ? .serverError(nil)
                    : .networkUnavailable
                
                imageStates[item.id] = .failed(error)
                
                if case .networkUnavailable = error {
                    if !failedItems.contains(where: { $0.id == item.id }) {
                        failedItems.append(item)
                    }
                }
            }
        }
    }
    
    func getImage(for item: ImageItem) -> UIImage? {
        if case .loaded(let image) = imageStates[item.id] {
            return image
        }
        return nil
    }
}
