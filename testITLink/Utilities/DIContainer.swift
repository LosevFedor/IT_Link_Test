import Foundation

@MainActor
final class DIContainer {
    static let shared = DIContainer()
    
    private init() {}
    
    lazy var networkService = NetworkService()
    lazy var fileCacheService = FileCacheService()
    lazy var memoryCacheService = MemoryCacheService()
    lazy var networkMonitor = NetworkMonitor()
    
    lazy var imageLoaderService = ImageLoaderService(
        networkService: networkService,
        memoryCache: memoryCacheService,
        fileCache: fileCacheService
    )
    lazy var configService = ConfigService()
    
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            configService: configService,
            imageLoader: imageLoaderService,
            fileCache: fileCacheService,
            networkService: networkService, networkMonitor: networkMonitor
        )
    }
    
    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel()
    }
}
