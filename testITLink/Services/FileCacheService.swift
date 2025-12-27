
import Foundation

@MainActor
final class FileCacheService {
    private let fileManager = FileManager.default
    private let cacheURL: URL
    
    init() {
        cacheURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
    }
    
    func save<T: Encodable>(_ data: T, forKey key: String) async throws {
        let url = cacheURL.appendingPathComponent(key)
        let encoder = JSONEncoder()
        let data = try encoder.encode(data)
        try data.write(to: url)
    }
    
    func load<T: Decodable>(_ type: T.Type, forKey key: String) async throws -> T {
        let url = cacheURL.appendingPathComponent(key)
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        return try decoder.decode(type, from: data)
    }
    
    func fileExists(forKey key: String) -> Bool {
        let url = cacheURL.appendingPathComponent(key)
        return fileManager.fileExists(atPath: url.path)
    }
    
    func removeFile(forKey key: String) throws {
        let url = cacheURL.appendingPathComponent(key)
        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }
    
    func getCacheURL() -> URL {
        return cacheURL
    }
}
