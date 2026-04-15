import Foundation
import SwiftData

@Model
final class UserProfileModel {
    @Attribute(.unique) var id: UUID
    var nickname: String
    var gameLevel: Int
    var currentXP: Int
    var coins: Int
    var studyLevel: String
    var hasCompletedOnboarding: Bool
    var hasCompletedLevelTest: Bool
    var equipmentJSON: String
    var ownedItemIDs: [String]

    init(
        id: UUID,
        nickname: String,
        gameLevel: Int,
        currentXP: Int,
        coins: Int,
        studyLevel: String,
        hasCompletedOnboarding: Bool,
        hasCompletedLevelTest: Bool,
        equipmentJSON: String,
        ownedItemIDs: [String]
    ) {
        self.id = id
        self.nickname = nickname
        self.gameLevel = gameLevel
        self.currentXP = currentXP
        self.coins = coins
        self.studyLevel = studyLevel
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.hasCompletedLevelTest = hasCompletedLevelTest
        self.equipmentJSON = equipmentJSON
        self.ownedItemIDs = ownedItemIDs
    }
}

extension UserProfileModel {
    convenience init(from profile: UserProfile) {
        self.init(
            id: profile.id,
            nickname: profile.nickname,
            gameLevel: profile.gameLevel,
            currentXP: profile.currentXP,
            coins: profile.coins,
            studyLevel: profile.studyLevel.rawValue,
            hasCompletedOnboarding: profile.hasCompletedOnboarding,
            hasCompletedLevelTest: profile.hasCompletedLevelTest,
            equipmentJSON: profile.equipment.toJSONString(),
            ownedItemIDs: profile.ownedItemIDs
        )
    }

    func update(from profile: UserProfile) {
        id = profile.id
        nickname = profile.nickname
        gameLevel = profile.gameLevel
        currentXP = profile.currentXP
        coins = profile.coins
        studyLevel = profile.studyLevel.rawValue
        hasCompletedOnboarding = profile.hasCompletedOnboarding
        hasCompletedLevelTest = profile.hasCompletedLevelTest
        equipmentJSON = profile.equipment.toJSONString()
        ownedItemIDs = profile.ownedItemIDs
    }

    func toDomain() -> UserProfile {
        UserProfile(
            id: id,
            nickname: nickname,
            gameLevel: gameLevel,
            currentXP: currentXP,
            coins: coins,
            studyLevel: StudyLevel(rawValue: studyLevel) ?? .beginner,
            hasCompletedOnboarding: hasCompletedOnboarding,
            hasCompletedLevelTest: hasCompletedLevelTest,
            equipment: CharacterEquipment.fromJSONString(equipmentJSON),
            ownedItemIDs: ownedItemIDs
        )
    }
}

private extension CharacterEquipment {
    static func fromJSONString(_ json: String) -> CharacterEquipment {
        guard
            let data = json.data(using: .utf8),
            let decoded = try? JSONDecoder().decode(CharacterEquipment.self, from: data)
        else {
            return CharacterEquipment()
        }
        return decoded
    }

    func toJSONString() -> String {
        guard
            let data = try? JSONEncoder().encode(self),
            let string = String(data: data, encoding: .utf8)
        else {
            return "{}"
        }
        return string
    }
}
