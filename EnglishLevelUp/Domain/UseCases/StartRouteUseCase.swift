import Foundation

enum StartDestination {
    case onboarding
    case levelTest
    case home
}

struct StartRouteUseCase {
    func resolveStartDestination(profile: UserProfile?) -> StartDestination {
        guard let profile else { return .onboarding }
        if !profile.hasCompletedOnboarding { return .onboarding }
        if !profile.hasCompletedLevelTest { return .levelTest }
        return .home
    }
}
