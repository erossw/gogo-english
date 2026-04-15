import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @State private var didBootstrap = false
    @State private var onboardingViewModel: OnboardingViewModel?
    @State private var levelTestViewModel: LevelTestViewModel?
    @State private var homeViewModel: HomeViewModel?
    @State private var wordStudyViewModel: WordStudyViewModel?

    var body: some View {
        Group {
            destination(for: router.currentRoute)
        }
        .task {
            await bootstrapIfNeeded()
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        if !didBootstrap {
            ProgressView("Preparing app...")
        } else {
            switch route {
            case .onboarding:
                if let onboardingViewModel {
                    OnboardingView(viewModel: onboardingViewModel) {
                        router.navigate(to: .levelTest)
                    }
                } else {
                    ProgressView("Preparing onboarding...")
                }
            case .levelTest:
                if let levelTestViewModel {
                    LevelTestView(viewModel: levelTestViewModel) {
                        router.navigate(to: .home)
                    }
                } else {
                    ProgressView("Preparing level test...")
                }
            case .home:
                if let homeViewModel {
                    HomeView(viewModel: homeViewModel) {
                        wordStudyViewModel?.startNewSession()
                        router.navigate(to: .wordStudy)
                    }
                } else {
                    ProgressView("Preparing home...")
                }
            case .wordStudy:
                if let wordStudyViewModel {
                    WordStudyView(viewModel: wordStudyViewModel) {
                        router.navigate(to: .home)
                    }
                } else {
                    ProgressView("Preparing study...")
                }
            }
        }
    }

    private func bootstrapIfNeeded() async {
        guard !didBootstrap else { return }

        let userRepository = DependencyFactory.userRepository(context: modelContext)
        let recordRepository = DependencyFactory.learningRecordRepository(context: modelContext)
        let seedService = SeedService(
            userRepository: userRepository,
            recordRepository: recordRepository
        )
        await seedService.seedIfNeeded()

        onboardingViewModel = OnboardingViewModel(userRepository: userRepository)
        levelTestViewModel = LevelTestViewModel(
            userRepository: userRepository,
            levelTestRepository: DependencyFactory.levelTestRepository()
        )
        homeViewModel = HomeViewModel(
            userRepository: userRepository,
            recordRepository: recordRepository
        )
        wordStudyViewModel = WordStudyViewModel(
            userRepository: userRepository,
            recordRepository: recordRepository,
            wordRepository: DependencyFactory.wordRepository()
        )

        let profile = try? await userRepository.fetchProfile()
        let destination = StartRouteUseCase().resolveStartDestination(profile: profile)
        router.decideStartRoute(
            hasProfile: destination != .onboarding,
            hasTestResult: destination == .home
        )
        didBootstrap = true
    }
}
