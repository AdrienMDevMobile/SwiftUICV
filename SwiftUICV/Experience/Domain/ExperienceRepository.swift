protocol ExperienceRepository {
    func experiences() async throws -> [Experience]
}
