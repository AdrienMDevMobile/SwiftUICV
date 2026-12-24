import SwiftUI

@main struct MyApp: App {
    private enum Screen {
        case experience, skills
    }

    /// Explicite : sans elle, iOS 27 ignore le premier changement d'onglet après le lancement.
    @State private var selectedScreen = Screen.experience
    private let experienceRepository: any ExperienceRepository
    private let skillsRepository: any SkillsRepository

    init() {
        #if DEBUG
        if let scenario = UITestScenario.current {
            experienceRepository = FakeExperienceRepository(scenario: scenario)
            skillsRepository = FakeSkillsRepository(scenario: scenario)
            return
        }
        #endif
        let loader = CachedLoader(store: Result { try CachedPayload.openStore() })
        experienceRepository = CachedExperienceRepository(loader: loader)
        skillsRepository = CachedSkillsRepository(loader: loader)
    }

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selectedScreen) {
                ExperienceScreen(repository: experienceRepository)
                    .tabItem { Label(.tabExperience, systemImage: "briefcase") }
                    .tag(Screen.experience)
                SkillsScreen(repository: skillsRepository)
                    .tabItem { Label(.tabSkills, systemImage: "lightbulb") }
                    .tag(Screen.skills)
            }
            .tint(.border)
        }
    }
}
