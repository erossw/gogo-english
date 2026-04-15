import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @State private var didBootstrap = false

    var body: some View {
        NavigationStack(path: Binding(
            get: { router.path },
            set: { router.path = $0 }
        )) {
            destination(for: router.rootRoute)
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                }
        }
        .task {
            await bootstrapIfNeeded()
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .onboarding:
            OnboardingView(
                viewModel: OnboardingViewModel(
                    userRepository: DependencyFactory.userRepository(context: modelContext)
                )
            ) {
                router.push(.levelTest)
            }
        case .levelTest:
            LevelTestView(
                viewModel: LevelTestViewModel(
                    userRepository: DependencyFactory.userRepository(context: modelContext),
                    levelTestRepository: DependencyFactory.levelTestRepository()
                )
            ) {
                router.reset(to: .home)
            }
        case .home:
            HomeView(
                viewModel: HomeViewModel(
                    userRepository: DependencyFactory.userRepository(context: modelContext),
                    recordRepository: DependencyFactory.learningRecordRepository(context: modelContext)
                )
            )
        }
    }

    private func bootstrapIfNeeded() async {
        guard !didBootstrap else { return }
        didBootstrap = true

        let userRepository = DependencyFactory.userRepository(context: modelContext)
        let seedService = SeedService(
            userRepository: userRepository,
            recordRepository: DependencyFactory.learningRecordRepository(context: modelContext)
        )
        await seedService.seedIfNeeded()

        let profile = try? await userRepository.fetchProfile()
        let destination = StartRouteUseCase().resolveStartDestination(profile: profile)
        router.decideStartRoute(
            hasProfile: destination != .onboarding,
            hasTestResult: destination == .home
        )
    }
}
