#if DEBUG
import Foundation

/// Argument de lancement `-uiTestScenario content|error|loading`.
enum UITestScenario: String {
    case content, error, loading

    static var current: UITestScenario? {
        UserDefaults.standard.string(forKey: "uiTestScenario").flatMap(UITestScenario.init)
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
