import Foundation

final class SeedService {
    private let userRepository: any UserRepositoryProtocol
    private let recordRepository: any LearningRecordRepositoryProtocol

    init(
        userRepository: any UserRepositoryProtocol,
        recordRepository: any LearningRecordRepositoryProtocol
    ) {
        self.userRepository = userRepository
        self.recordRepository = recordRepository
    }

    func seedIfNeeded() async {
        do {
            if try await userRepository.fetchProfile() == nil {
                let profile = UserProfile(
                    id: UUID(),
                    nickname: "",
                    gameLevel: GameConstants.initialGameLevel,
                    currentXP: GameConstants.initialXP,
                    coins: GameConstants.initialCoins,
                    studyLevel: .beginner,
                    hasCompletedOnboarding: false,
                    hasCompletedLevelTest: false,
                    equipment: CharacterEquipment(),
                    ownedItemIDs: []
                )
                try await userRepository.saveProfile(profile)
            }
            try await recordRepository.seedSampleIfNeeded()
        } catch {
            // Seed failure should not block app startup.
        }
    }
}
