import Foundation
import Observation

@Observable
final class OnboardingViewModel {
    static let maxNicknameLength = 12
    var nickname = ""
    var isSaving = false
    var errorMessage: String?

    private let userRepository: any UserRepositoryProtocol

    init(userRepository: any UserRepositoryProtocol) {
        self.userRepository = userRepository
    }

    var canSubmit: Bool {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.count <= Self.maxNicknameLength
    }

    func enforceNicknameLimit() {
        if nickname.count > Self.maxNicknameLength {
            nickname = String(nickname.prefix(Self.maxNicknameLength))
        }
    }

    func submit() async -> Bool {
        guard canSubmit else { return false }
        isSaving = true
        defer { isSaving = false }

        do {
            try await userRepository.markOnboardingCompleted(
                nickname: nickname.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
