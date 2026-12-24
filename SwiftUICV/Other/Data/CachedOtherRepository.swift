struct CachedOtherRepository: OtherRepository {
    let loader: CachedLoader

    func other() async throws -> Other {
        try await loader.load(
            key: "other",
            path: "/fr/others/others.json",
            convert: { (dto: OtherDTO) in dto.domain },
            isEmpty: \.isEmpty
        )
    }
}
