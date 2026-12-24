#if DEBUG
import Foundation
import UIKit

/// Argument de lancement `-uiTestScenario content|error|loading`.
enum UITestScenario: String {
    case content, error, loading

    static var current: UITestScenario? {
        UserDefaults.standard.string(forKey: "uiTestScenario").flatMap(UITestScenario.init)
    }

    /// La seule image des scénarios et des previews : un carré gris.
    static func grayImage(_ url: URL) async throws -> UIImage {
        let size = CGSize(width: 100, height: 100)
        return UIGraphicsImageRenderer(size: size).image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    func result<Value>(_ content: Value) async throws -> Value {
        switch self {
        case .content: return content
        case .error: throw URLError(.notConnectedToInternet)
        case .loading:
            try await Task.sleep(for: .seconds(3600))
            return content
        }
    }
}
#endif
