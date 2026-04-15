import Foundation

struct UserProfile: Identifiable, Codable, Equatable {
    var id: UUID
    var nickname: String
    var gameLevel: Int
    var currentXP: Int
    var coins: Int
    var studyLevel: StudyLevel
    var hasCompletedOnboarding: Bool
    var hasCompletedLevelTest: Bool
    var equipment: CharacterEquipment
    var ownedItemIDs: [String]

    static let empty = UserProfile(
        id: UUID(),
        nickname: "",
        gameLevel: 1,
        currentXP: 0,
        coins: 0,
        studyLevel: .beginner,
        hasCompletedOnboarding: false,
        hasCompletedLevelTest: false,
        equipment: CharacterEquipment(),
        ownedItemIDs: []
    )
}
