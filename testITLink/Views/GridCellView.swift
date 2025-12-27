import SwiftUI

struct GridCellView: View {
    @EnvironmentObject private var networkMonitor: NetworkMonitor
    
    let item: ImageItem
    let imageState: ImageState

    var body: some View {
        ZStack {
            switch imageState {
            case .loaded(let image):
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            case .loading:
                ProgressView()
                    .scaleEffect(0.8)
            case .idle:
                // Никогда не должно быть, но на всякий
                Image(systemName: "photo.fill")
                    .foregroundColor(.gray)
            case .failed(let error):
                switch error {
                case .networkUnavailable:
                    // Только если ошибка именно "нет сети"
                    VStack(spacing: 4) {
                        Image(systemName: "wifi.slash")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("Нет сети")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                case .serverError, .decodingFailed:
                    // Битая картинка — всегда показываем заглушку
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: 40))
                        .foregroundColor(.red)
                }
            }
        }
        .frame(width: 120, height: 120)
        .clipped()
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.primary.opacity(0.2), lineWidth: 0.5)
        )
    }
}
