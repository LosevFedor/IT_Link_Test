import Foundation
import SwiftUI

final class ConfigService: ObservableObject {
    @AppStorage("appTheme") var appTheme: AppTheme = .system
    @AppStorage("hasCachedImageList") var hasCachedImageList = false
}
