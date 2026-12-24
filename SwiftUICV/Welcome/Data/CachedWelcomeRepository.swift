struct CachedWelcomeRepository: WelcomeRepository {
    let loader: CachedLoader

    func welcome() async throws -> Welcome {
        try await loader.load(
            key: "welcome",
            path: "/fr/welcome/welcome.json",
            convert: { (dto: WelcomeDTO) in dto.domain },
            isEmpty: \.elements.isEmpty
        )
    }
}
