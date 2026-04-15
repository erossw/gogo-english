import XCTest
@testable import EnglishLevelUp

final class OnboardingViewModelTests: XCTestCase {
    func testNicknameLengthIsLimited() {
        let viewModel = OnboardingViewModel(userRepository: MockUserRepository())
        viewModel.nickname = "abcdefghijklmnop"
        viewModel.enforceNicknameLimit()
        XCTAssertEqual(viewModel.nickname.count, OnboardingViewModel.maxNicknameLength)
    }

    func testCanSubmitRequiresNonEmptyTrimmedNickname() {
        let viewModel = OnboardingViewModel(userRepository: MockUserRepository())
        viewModel.nickname = "   "
        XCTAssertFalse(viewModel.canSubmit)
    }
}

private final class MockUserRepository: UserRepositoryProtocol {
    func fetchProfile() async throws -> UserProfile? { nil }
    func saveProfile(_ profile: UserProfile) async throws {}
    func updateStudyLevel(_ level: StudyLevel) async throws {}
    func markOnboardingCompleted(nickname: String) async throws {}
    func markLevelTestCompleted() async throws {}
    func applyReward(xp: Int, coins: Int) async throws {}
}
