import XCTest
@testable import EnglishLevelUp

final class LevelTestViewModelTests: XCTestCase {
    func testSubmitAnswerCompletesAndUpdatesLevelToAdvanced() async {
        let userRepository = MockUserRepository()
        let repo = MockLevelTestRepository(questions: makeQuestionPool())
        let viewModel = LevelTestViewModel(
            userRepository: userRepository,
            levelTestRepository: repo
        )

        await viewModel.loadQuestionsIfNeeded()
        for _ in 0..<viewModel.questions.count {
            viewModel.selectedOption = "A"
            _ = await viewModel.submitAnswer()
        }

        XCTAssertEqual(userRepository.updatedStudyLevel, .advanced)
        XCTAssertTrue(userRepository.didMarkLevelTestCompleted)
    }

    func testSubmitAnswerCompletesAndUpdatesLevelToIntermediate() async {
        let userRepository = MockUserRepository()
        let repo = MockLevelTestRepository(questions: makeQuestionPool())
        let viewModel = LevelTestViewModel(
            userRepository: userRepository,
            levelTestRepository: repo
        )

        await viewModel.loadQuestionsIfNeeded()
        for _ in 0..<viewModel.questions.count {
            guard let difficulty = viewModel.currentQuestion?.difficulty else {
                XCTFail("Missing current question")
                return
            }
            viewModel.selectedOption = difficulty == .advanced ? "B" : "A"
            _ = await viewModel.submitAnswer()
        }

        XCTAssertEqual(userRepository.updatedStudyLevel, .intermediate)
        XCTAssertTrue(userRepository.didMarkLevelTestCompleted)
    }

    func testSubmitAnswerCompletesAndUpdatesLevelToBeginner() async {
        let userRepository = MockUserRepository()
        let repo = MockLevelTestRepository(questions: makeQuestionPool())
        let viewModel = LevelTestViewModel(
            userRepository: userRepository,
            levelTestRepository: repo
        )

        await viewModel.loadQuestionsIfNeeded()
        for _ in 0..<viewModel.questions.count {
            guard let difficulty = viewModel.currentQuestion?.difficulty else {
                XCTFail("Missing current question")
                return
            }
            viewModel.selectedOption = difficulty == .beginner ? "A" : "B"
            _ = await viewModel.submitAnswer()
        }

        XCTAssertEqual(userRepository.updatedStudyLevel, .beginner)
        XCTAssertTrue(userRepository.didMarkLevelTestCompleted)
    }
}

private func makeQuestionPool() -> [LevelTestQuestion] {
    var questions: [LevelTestQuestion] = []
    for i in 0..<4 {
        questions.append(.init(id: "b\(i)", question: "b", options: ["A", "B"], answer: "A", difficulty: .beginner))
    }
    for i in 0..<3 {
        questions.append(.init(id: "i\(i)", question: "i", options: ["A", "B"], answer: "A", difficulty: .intermediate))
    }
    for i in 0..<3 {
        questions.append(.init(id: "a\(i)", question: "a", options: ["A", "B"], answer: "A", difficulty: .advanced))
    }
    return questions
}

private final class MockLevelTestRepository: LevelTestRepositoryProtocol {
    private let questions: [LevelTestQuestion]
    init(questions: [LevelTestQuestion]) {
        self.questions = questions
    }
    func fetchQuestions() async throws -> [LevelTestQuestion] { questions }
}

private final class MockUserRepository: UserRepositoryProtocol {
    var updatedStudyLevel: StudyLevel?
    var didMarkLevelTestCompleted = false

    func fetchProfile() async throws -> UserProfile? { nil }
    func saveProfile(_ profile: UserProfile) async throws {}
    func updateStudyLevel(_ level: StudyLevel) async throws { updatedStudyLevel = level }
    func markOnboardingCompleted(nickname: String) async throws {}
    func markLevelTestCompleted() async throws { didMarkLevelTestCompleted = true }
    func applyReward(xp: Int, coins: Int) async throws {}
}
