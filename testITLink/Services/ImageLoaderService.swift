
import Foundation
import UIKit

@MainActor
final class ImageLoaderService {
    private let networkService: NetworkService
    private let memoryCache: MemoryCacheService
    private let fileCache: FileCacheService
    private let maxRetries = 3
    private let retryDelay: TimeInterval = 1.0

    init(
        networkService: NetworkService,
        memoryCache: MemoryCacheService,
        fileCache: FileCacheService
    ) {
        self.networkService = networkService
        self.memoryCache = memoryCache
        self.fileCache = fileCache
    }

    func loadImage(from url: URL, for item: ImageItem) async -> UIImage? {
        let key = url.absoluteString
        
        if let image = memoryCache.image(forKey: key) {
            return image
        }
        
        do {
            if fileCache.fileExists(forKey: key) {
                let data = try Data(contentsOf: fileCache.getCacheURL().appendingPathComponent(key))
                if let image = UIImage(data: data) {
                    memoryCache.setImage(image, forKey: key)
                    return image
                }
            }
        } catch {
            print("NOT FILE ")
        }
        
        var attempt = 0
        var lastError: Error?
        while attempt < maxRetries {
            do {
                let image = try await networkService.fetchImage(from: url)
                await cacheImage(image, forKey: key)
                return image
            } catch {
                lastError = error
                attempt += 1
                if attempt < maxRetries {
                    try? await Task.sleep(nanoseconds: UInt64(retryDelay * 1_000_000_000))
                }
            }
        }
        
        print("Failed to load image after \(maxRetries) attempts: \(lastError?.localizedDescription ?? "unknown")")
        return nil
    }

    private func cacheImage(_ image: UIImage, forKey key: String) async {
        memoryCache.setImage(image, forKey: key)
        if let data = image.pngData() ?? image.jpegData(compressionQuality: 0.9) {
            let url = fileCache.getCacheURL().appendingPathComponent(key)
            try? data.write(to: url)
        }
    }
}
