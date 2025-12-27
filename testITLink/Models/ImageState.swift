
import UIKit

enum ImageState {
    case idle
    case loading
    case loaded(UIImage)
    case failed(ImageLoadError)
}

enum ImageLoadError: Error {
    case networkUnavailable
    case serverError(Error?)
    case decodingFailed
}

extension ImageState: Equatable {
    static func == (lhs: ImageState, rhs: ImageState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle),
             (.loading, .loading),
             (.loaded, .loaded):
            return true
        case (.failed, .failed):
            return true
        default:
            return false
        }
    }
}
