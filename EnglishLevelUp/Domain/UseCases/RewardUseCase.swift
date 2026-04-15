import Foundation

struct SessionReward: Equatable {
    let xp: Int
    let coins: Int
}

// TODO: Reuse this use case when WordStudy adopts O/X interaction tracking.
struct RewardUseCase {
    func calculateSessionReward(
        correctCount: Int,
        totalCount: Int,
        streakHistory: [Bool]
    ) -> SessionReward {
        var xp = correctCount * GameConstants.xpPerCorrectAnswer
        xp += GameConstants.xpPerSessionComplete

        var currentStreak = 0
        for correct in streakHistory {
            if correct {
                currentStreak += 1
                if currentStreak == 3 { xp += GameConstants.xpBonusStreak3 }
                if currentStreak == 5 { xp += GameConstants.xpBonusStreak5 }
            } else {
                currentStreak = 0
            }
        }

        let coins = GameConstants.coinPerSession + (correctCount == totalCount ? 5 : 0)
        return SessionReward(xp: xp, coins: coins)
    }
}
