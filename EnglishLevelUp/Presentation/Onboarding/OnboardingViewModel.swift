import Foundation
import Observation

@Observable
final class OnboardingViewModel {
    var nickname = ""
    var isSaving = false
    var errorMessage: String?

    private let userRepository: any UserRepositoryProtocol

    init(userRepository: any UserRepositoryProtocol) {
        self.userRepository = userRepository
    }

    var canSubmit: Bool {
        !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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
