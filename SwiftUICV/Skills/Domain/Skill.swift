struct Skill {
    enum Detail {
        /// De 0 à 1.
        case percentage(targetValue: Float)
        case subSkills(first: String, second: String)
    }

    let name: String
    let detail: Detail
    /// HTML léger.
    let explanation: String
}
