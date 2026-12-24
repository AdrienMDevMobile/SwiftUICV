import SwiftUI
import UIKit

@main struct MyApp: App {
    private enum Screen {
        case welcome, experience, skills, other
    }

    /// Explicite : sans elle, iOS 27 ignore le premier changement d'onglet après le lancement.
    @State private var selectedScreen = Screen.welcome
    private let experienceRepository: any ExperienceRepository
    private let loadImage: @MainActor (URL) async throws -> UIImage
    private let otherRepository: any OtherRepository
    private let skillsRepository: any SkillsRepository
    private let welcomeRepository: any WelcomeRepository

    init() {
        #if DEBUG
        if let scenario = UITestScenario.current {
            experienceRepository = FakeExperienceRepository(scenario: scenario)
            loadImage = UITestScenario.grayImage
            otherRepository = FakeOtherRepository(scenario: scenario)
            skillsRepository = FakeSkillsRepository(scenario: scenario)
            welcomeRepository = FakeWelcomeRepository(scenario: scenario)
            return
        }
        #endif
        let loader = CachedLoader(store: Result { try CachedPayload.openStore() })
        experienceRepository = CachedExperienceRepository(loader: loader)
        loadImage = EnvironmentValues().loadImage
        otherRepository = CachedOtherRepository(loader: loader)
        skillsRepository = CachedSkillsRepository(loader: loader)
        welcomeRepository = CachedWelcomeRepository(loader: loader)
    }

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selectedScreen) {
                WelcomeScreen(repository: welcomeRepository)
                    .tabItem { Label(.tabWelcome, systemImage: "house") }
                    .tag(Screen.welcome)
                ExperienceScreen(repository: experienceRepository)
                    .tabItem { Label(.tabExperience, systemImage: "briefcase") }
                    .tag(Screen.experience)
                SkillsScreen(repository: skillsRepository)
                    .tabItem { Label(.tabSkills, systemImage: "lightbulb") }
                    .tag(Screen.skills)
                OtherScreen(repository: otherRepository)
                    .tabItem { Label(.tabOther, systemImage: "ellipsis.rectangle") }
                    .tag(Screen.other)
            }
            .tint(.border)
            .environment(\.loadImage, loadImage)
        }
    }
}
