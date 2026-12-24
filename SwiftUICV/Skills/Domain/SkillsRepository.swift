protocol SkillsRepository {
    func skills() async throws -> [Skill]
}
