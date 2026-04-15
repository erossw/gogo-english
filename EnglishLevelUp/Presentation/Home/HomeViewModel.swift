import Foundation
import Observation

@Observable
final class HomeViewModel {
    var profile: UserProfile?
    var records: [LearningRecord] = []
    var isLoading = false
    var errorMessage: String?

    private let userRepository: any UserRepositoryProtocol
    private let recordRepository: any LearningRecordRepositoryProtocol

    init(
        userRepository: any UserRepositoryProtocol,
        recordRepository: any LearningRecordRepositoryProtocol
    ) {
        self.userRepository = userRepository
        self.recordRepository = recordRepository
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            profile = try await userRepository.fetchProfile()
            records = try await recordRepository.fetchRecent(limit: 5)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
