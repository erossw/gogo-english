import Observation

enum AppRoute: Hashable {
    case onboarding
    case levelTest
    case home
    case wordStudy
}

@Observable
final class AppRouter {
    var currentRoute: AppRoute = .onboarding

    func decideStartRoute(hasProfile: Bool, hasTestResult: Bool) {
        if !hasProfile {
            navigate(to: .onboarding)
        } else if !hasTestResult {
            navigate(to: .levelTest)
        } else {
            navigate(to: .home)
        }
    }

    func navigate(to route: AppRoute) {
        currentRoute = route
    }
}
