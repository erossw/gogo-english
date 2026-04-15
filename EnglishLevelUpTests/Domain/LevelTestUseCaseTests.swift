import XCTest
@testable import EnglishLevelUp

final class LevelTestUseCaseTests: XCTestCase {
    func testEvaluateReturnsAdvancedWhenAdvancedCorrectAtLeastTwo() {
        let useCase = LevelTestUseCase()
        let answers = [
            LevelTestAnswer(difficulty: .advanced, isCorrect: true),
            LevelTestAnswer(difficulty: .advanced, isCorrect: true),
            LevelTestAnswer(difficulty: .intermediate, isCorrect: false)
        ]
        XCTAssertEqual(useCase.evaluate(answers: answers), .advanced)
    }

    func testEvaluateReturnsIntermediateWhenIntermediateCorrectAtLeastTwo() {
        let useCase = LevelTestUseCase()
        let answers = [
            LevelTestAnswer(difficulty: .intermediate, isCorrect: true),
            LevelTestAnswer(difficulty: .intermediate, isCorrect: true),
            LevelTestAnswer(difficulty: .advanced, isCorrect: false)
        ]
        XCTAssertEqual(useCase.evaluate(answers: answers), .intermediate)
    }
}
