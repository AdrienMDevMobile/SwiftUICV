struct CachedExperienceRepository: ExperienceRepository {
    let loader: CachedLoader

    func experiences() async throws -> [Experience] {
        try await loader.load(
            key: "experience",
            path: "/fr/experience/experiences.json",
            convert: { (dtos: [ExperienceDTO]) in dtos.map(\.domain) },
            isEmpty: \.isEmpty
        )
    }
}
