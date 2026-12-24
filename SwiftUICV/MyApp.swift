import SwiftUI
import UIKit

@main struct MyApp: App {
    private let experienceRepository: any ExperienceRepository
    private let loadImage: @MainActor (URL) async throws -> UIImage

    init() {
        #if DEBUG
        if let scenario = UITestScenario.current {
            experienceRepository = FakeExperienceRepository(scenario: scenario)
            loadImage = UITestScenario.grayImage
            return
        }
        #endif
        let loader = CachedLoader(store: Result { try CachedPayload.openStore() })
        experienceRepository = CachedExperienceRepository(loader: loader)
        loadImage = ImageLoader.load
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                ExperienceScreen(repository: experienceRepository)
                    .tabItem { Label(.tabExperience, systemImage: "briefcase") }
            }
            .tint(.border)
            .environment(\.loadImage, loadImage)
        }
    }
}
