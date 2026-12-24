struct SkillDTO: Decodable {
    struct SubSkills: Decodable {
        let first: String
        let second: String
    }

    let name: String
    let targetValue: Float?
    let subSkills: SubSkills?
    let explanation: String

    /// `nil` = ni pourcentage ni sous-compétences : la compétence est ignorée.
    var domain: Skill? {
        let detail: Skill.Detail
        if let targetValue {
            detail = .percentage(targetValue: targetValue)
        } else if let subSkills {
            detail = .subSkills(first: subSkills.first, second: subSkills.second)
        } else {
            return nil
        }
        return Skill(name: name, detail: detail, explanation: explanation)
    }
}
