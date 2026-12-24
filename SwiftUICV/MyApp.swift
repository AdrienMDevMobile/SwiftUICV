import SwiftUI

@main struct MyApp: App {
    private let experienceRepository: any ExperienceRepository

    init() {
        #if DEBUG
        if let scenario = UITestScenario.current {
            experienceRepository = FakeExperienceRepository(scenario: scenario)
            return
        }
        #endif
        let loader = CachedLoader(store: Result { try CachedPayload.openStore() })
        experienceRepository = CachedExperienceRepository(loader: loader)
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                ExperienceScreen(repository: experienceRepository)
                    .tabItem { Label(.tabExperience, systemImage: "briefcase") }
            }
            .tint(.border)
        }
    }
}
