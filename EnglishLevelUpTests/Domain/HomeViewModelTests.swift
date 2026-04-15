import XCTest
@testable import EnglishLevelUp

final class HomeViewModelTests: XCTestCase {
    func testLoadPopulatesProfileAndRecords() async {
        let profile = UserProfile(
            id: UUID(),
            nickname: "Alex",
            gameLevel: 2,
            currentXP: 40,
            coins: 30,
            studyLevel: .beginner,
            hasCompletedOnboarding: true,
            hasCompletedLevelTest: true,
            equipment: CharacterEquipment(),
            ownedItemIDs: []
        )
        let records = [
            LearningRecord(
                id: UUID(),
                date: Date(),
                studiedWordCount: 10,
                correctCount: 9,
                incorrectCount: 1,
                earnedXP: 90,
                earnedCoins: 10,
                studyLevel: .beginner
            )
        ]

        let viewModel = HomeViewModel(
            userRepository: MockUserRepository(profile: profile),
            recordRepository: MockLearningRecordRepository(records: records)
        )
        await viewModel.load()

        XCTAssertEqual(viewModel.profile?.nickname, "Alex")
        XCTAssertEqual(viewModel.records.count, 1)
    }
}

private final class MockUserRepository: UserRepositoryProtocol {
    let profile: UserProfile
    init(profile: UserProfile) {
        self.profile = profile
    }
    func fetchProfile() async throws -> UserProfile? { profile }
    func saveProfile(_ profile: UserProfile) async throws {}
    func updateStudyLevel(_ level: StudyLevel) async throws {}
    func markOnboardingCompleted(nickname: String) async throws {}
    func markLevelTestCompleted() async throws {}
    func applyReward(xp: Int, coins: Int) async throws {}
}

private final class MockLearningRecordRepository: LearningRecordRepositoryProtocol {
    let records: [LearningRecord]
    init(records: [LearningRecord]) {
        self.records = records
    }
    func fetchRecent(limit: Int) async throws -> [LearningRecord] { records }
    func seedSampleIfNeeded() async throws {}
    func appendRecord(_ record: LearningRecord) async throws {}
}
