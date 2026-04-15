import XCTest
@testable import EnglishLevelUp

final class StartRouteUseCaseTests: XCTestCase {
    func testResolveOnboardingWhenProfileIsNil() {
        let useCase = StartRouteUseCase()
        XCTAssertEqual(useCase.resolveStartDestination(profile: nil), .onboarding)
    }

    func testResolveLevelTestWhenOnboardingDoneAndTestNotDone() {
        let useCase = StartRouteUseCase()
        let profile = UserProfile(
            id: UUID(),
            nickname: "Tom",
            gameLevel: 1,
            currentXP: 0,
            coins: 0,
            studyLevel: .beginner,
            hasCompletedOnboarding: true,
            hasCompletedLevelTest: false,
            equipment: CharacterEquipment(),
            ownedItemIDs: []
        )
        XCTAssertEqual(useCase.resolveStartDestination(profile: profile), .levelTest)
    }
}
