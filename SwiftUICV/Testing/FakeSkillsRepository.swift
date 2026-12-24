#if DEBUG
struct FakeSkillsRepository: SkillsRepository {
    let scenario: UITestScenario

    func skills() async throws -> [Skill] {
        try await scenario.result([
            Skill(
                name: "Ut enim",
                detail: .percentage(targetValue: 0.8),
                explanation: "Ullamco <b>laboris</b><br>nisi ut aliquip"
            ),
            Skill(
                name: "Minim veniam",
                detail: .subSkills(first: "Quis nostrud", second: "Exercitation"),
                explanation: "Ex ea commodo consequat"
            ),
            Skill(
                name: "Duis aute",
                detail: .percentage(targetValue: 0.6),
                explanation: "Irure dolor in reprehenderit"
            ),
            Skill(
                name: "Excepteur sint",
                detail: .percentage(targetValue: 0.5),
                explanation: "Occaecat cupidatat non proident"
            ),
        ])
    }
}
#endif
