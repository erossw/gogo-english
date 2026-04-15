import Foundation
import SwiftData

@MainActor
final class LocalUserRepository: UserRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchProfile() async throws -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfileModel>()
        return try context.fetch(descriptor).first?.toDomain()
    }

    func saveProfile(_ profile: UserProfile) async throws {
        let descriptor = FetchDescriptor<UserProfileModel>()
        if let existing = try context.fetch(descriptor).first {
            existing.update(from: profile)
        } else {
            context.insert(UserProfileModel(from: profile))
        }
        try context.save()
    }

    func updateStudyLevel(_ level: StudyLevel) async throws {
        guard let profile = try await fetchProfile() else { throw AppError.profileNotFound }
        var updated = profile
        updated.studyLevel = level
        try await saveProfile(updated)
    }

    func markOnboardingCompleted(nickname: String) async throws {
        guard let profile = try await fetchProfile() else { throw AppError.profileNotFound }
        var updated = profile
        updated.nickname = nickname
        updated.hasCompletedOnboarding = true
        try await saveProfile(updated)
    }

    func markLevelTestCompleted() async throws {
        guard let profile = try await fetchProfile() else { throw AppError.profileNotFound }
        var updated = profile
        updated.hasCompletedLevelTest = true
        try await saveProfile(updated)
    }

    func applyReward(xp: Int, coins: Int) async throws {
        guard let profile = try await fetchProfile() else { throw AppError.profileNotFound }
        var updated = profile
        updated.currentXP += xp
        updated.coins += coins

        while updated.currentXP >= GameConstants.xpThreshold(for: updated.gameLevel) {
            updated.currentXP -= GameConstants.xpThreshold(for: updated.gameLevel)
            updated.gameLevel += 1
            updated.coins += GameConstants.coinLevelUp
        }

        try await saveProfile(updated)
    }
}
