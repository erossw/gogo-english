import Observation
import SwiftUI

enum AppRoute: Hashable {
    case onboarding
    case levelTest
    case home
}

@Observable
final class AppRouter {
    var rootRoute: AppRoute = .onboarding
    var path = NavigationPath()

    func decideStartRoute(hasProfile: Bool, hasTestResult: Bool) {
        if !hasProfile {
            reset(to: .onboarding)
        } else if !hasTestResult {
            reset(to: .levelTest)
        } else {
            reset(to: .home)
        }
    }

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func reset(to route: AppRoute) {
        rootRoute = route
        path = NavigationPath()
    }
}
