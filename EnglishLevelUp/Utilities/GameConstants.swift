import Foundation

enum GameConstants {
    static let initialCoins = 20
    static let initialGameLevel = 1
    static let initialXP = 0

    static let xpPerCorrectAnswer = 10
    static let xpBonusStreak3 = 5
    static let xpBonusStreak5 = 10
    static let xpPerSessionComplete = 20

    static let coinPerSession = 5
    static let coinLevelUp = 50

    static func xpThreshold(for level: Int) -> Int {
        max(level, 1) * 100
    }
}
