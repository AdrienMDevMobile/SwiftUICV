import SwiftUI
import UIKit

// Écrit à la main : `@Entry` émet un avertissement pour toute fonction.
private struct LoadImageKey: EnvironmentKey {
    static let defaultValue: @MainActor (URL) async throws -> UIImage = ImageLoader.load
}

extension EnvironmentValues {
    var loadImage: @MainActor (URL) async throws -> UIImage {
        get { self[LoadImageKey.self] }
        set { self[LoadImageKey.self] = newValue }
    }
}

/// Une image déjà vue reste lisible hors-ligne grâce au cache disque de sa session.
enum ImageLoader {
    private static let cache = URLCache(
        memoryCapacity: 5_000_000,
        diskCapacity: 50_000_000,
        directory: .cachesDirectory.appending(path: "Images")
    )

    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = cache
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        return URLSession(configuration: configuration)
    }()

    static func load(_ url: URL) async throws -> UIImage {
        let request = URLRequest(url: url)
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200, let image = UIImage(data: data) else {
            // Sans quoi une réponse d'erreur mise en cache serait resservie à chaque nouvel essai.
            cache.removeCachedResponse(for: request)
            throw URLError(.badServerResponse)
        }
        return image
    }
}
