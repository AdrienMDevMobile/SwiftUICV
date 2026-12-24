import Foundation
import SwiftData

@Model final class CachedPayload {
    @Attribute(.unique) var key: String
    var json: Data

    init(key: String, json: Data) {
        self.key = key
        self.json = json
    }

    /// Une base impossible à ouvrir est supprimée et recréée vide : tout son contenu est retéléchargeable.
    static func openStore() throws -> ModelContainer {
        let configuration = ModelConfiguration()
        do {
            return try ModelContainer(for: CachedPayload.self, configurations: configuration)
        } catch {
            for suffix in ["", "-wal", "-shm"] {
                try? FileManager.default.removeItem(atPath: configuration.url.path + suffix)
            }
            return try ModelContainer(for: CachedPayload.self, configurations: configuration)
        }
    }
}
