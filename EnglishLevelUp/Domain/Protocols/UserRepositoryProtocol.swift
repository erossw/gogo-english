import Foundation

protocol UserRepositoryProtocol {
    func fetchProfile() async throws -> UserProfile?
    func saveProfile(_ profile: UserProfile) async throws
    func updateStudyLevel(_ level: StudyLevel) async throws
    func markOnboardingCompleted(nickname: String) async throws
    func markLevelTestCompleted() async throws
    func applyReward(xp: Int, coins: Int) async throws
}
