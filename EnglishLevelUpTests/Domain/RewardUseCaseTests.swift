import XCTest
@testable import EnglishLevelUp

final class RewardUseCaseTests: XCTestCase {
    func testCalculateSessionRewardWithFiveStreak() {
        let useCase = RewardUseCase()
        let reward = useCase.calculateSessionReward(
            correctCount: 5,
            totalCount: 5,
            streakHistory: [true, true, true, true, true]
        )
        let expectedXP = 5 * GameConstants.xpPerCorrectAnswer
            + GameConstants.xpPerSessionComplete
            + GameConstants.xpBonusStreak3
            + GameConstants.xpBonusStreak5
        let expectedCoins = GameConstants.coinPerSession + 5

        XCTAssertEqual(reward.xp, expectedXP)
        XCTAssertEqual(reward.coins, expectedCoins)
    }
}
