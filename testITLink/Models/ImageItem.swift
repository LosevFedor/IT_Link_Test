
import SwiftUI
import UIKit

struct ImageItem: Identifiable, Equatable, Hashable {
    let id = UUID()
    let rawString: String
    let url: URL?
}
