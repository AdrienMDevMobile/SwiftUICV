import Foundation
import SwiftData

/// Le cache est la seule source de ce qui est affiché : une fois rempli, il n'est plus jamais rechargé.
struct CachedLoader {
    private static let baseURL = "https://pub-fba7df2a6bea4ada805f19cb1dc2292b.r2.dev"

    /// Un échec d'ouverture remonte au chargement, donc à la page Erreur.
    let store: Result<ModelContainer, any Error>

    func load<DTO: Decodable, Value>(
        key: String,
        path: String,
        convert: (DTO) throws -> Value,
        isEmpty: (Value) -> Bool
    ) async throws -> Value {
        let context = try store.get().mainContext

        func parse(_ json: Data) throws -> Value {
            let value = try convert(JSONDecoder().decode(DTO.self, from: json))
            if isEmpty(value) { throw URLError(.zeroByteResource) }
            return value
        }

        if let cached = try? payload(key, in: context), let value = try? parse(cached.json) {
            return value
        }

        guard let url = URL(string: Self.baseURL + path) else { throw URLError(.badURL) }
        // Sans le cache HTTP, qui pourrait resservir une réponse refusée plus bas.
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
        let (json, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        _ = try parse(json)

        do {
            if let stale = try payload(key, in: context) {
                stale.json = json
            } else {
                context.insert(CachedPayload(key: key, json: json))
            }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }

        guard let saved = try payload(key, in: context) else { throw CocoaError(.fileReadUnknown) }
        return try parse(saved.json)
    }

    private func payload(_ key: String, in context: ModelContext) throws -> CachedPayload? {
        try context.fetch(FetchDescriptor<CachedPayload>(predicate: #Predicate { $0.key == key })).first
    }
}
