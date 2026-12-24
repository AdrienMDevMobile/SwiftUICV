struct CachedSkillsRepository: SkillsRepository {
    let loader: CachedLoader

    func skills() async throws -> [Skill] {
        try await loader.load(
            key: "skills",
            path: "/fr/skills/skills.json",
            convert: { (dtos: [SkillDTO]) in dtos.compactMap(\.domain) },
            isEmpty: \.isEmpty
        )
    }
}
