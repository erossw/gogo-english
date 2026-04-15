import Foundation
import Observation

@Observable
final class WordStudyViewModel {
    var words: [Word] = []
    var currentIndex = 0
    var showMeaning = false
    var isLoading = false
    var errorMessage: String?

    private let userRepository: any UserRepositoryProtocol
    private let recordRepository: any LearningRecordRepositoryProtocol
    private let wordRepository: any WordRepositoryProtocol
    private let wordStudyUseCase: WordStudyUseCase

    init(
        userRepository: any UserRepositoryProtocol,
        recordRepository: any LearningRecordRepositoryProtocol,
        wordRepository: any WordRepositoryProtocol,
        wordStudyUseCase: WordStudyUseCase = WordStudyUseCase()
    ) {
        self.userRepository = userRepository
        self.recordRepository = recordRepository
        self.wordRepository = wordRepository
        self.wordStudyUseCase = wordStudyUseCase
    }

    var currentWord: Word? {
        guard words.indices.contains(currentIndex) else { return nil }
        return words[currentIndex]
    }

    var progressText: String {
        guard !words.isEmpty else { return "0/0" }
        return "\(min(currentIndex + 1, words.count))/\(words.count)"
    }

    func startNewSession() {
        words = []
        currentIndex = 0
        showMeaning = false
        errorMessage = nil
    }

    func loadSessionIfNeeded() async {
        guard words.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            guard let profile = try await userRepository.fetchProfile() else { throw AppError.profileNotFound }
            let allWords = try await wordRepository.fetchWords(level: profile.studyLevel)
            words = wordStudyUseCase.buildSessionWords(from: allWords)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func revealMeaning() {
        showMeaning = true
    }

    func nextWord() {
        if currentIndex < words.count - 1 {
            currentIndex += 1
            showMeaning = false
        }
    }

    func completeSession() async -> Bool {
        guard !words.isEmpty else { return false }

        do {
            guard let profile = try await userRepository.fetchProfile() else { throw AppError.profileNotFound }
            // Flashcard MVP: fixed completion reward to avoid inflated score.
            let rewardXP = GameConstants.xpPerSessionComplete
            let rewardCoins = GameConstants.coinPerSession
            try await userRepository.applyReward(xp: rewardXP, coins: rewardCoins)

            let record = LearningRecord(
                id: UUID(),
                date: Date(),
                studiedWordCount: words.count,
                correctCount: 0,
                incorrectCount: 0,
                earnedXP: rewardXP,
                earnedCoins: rewardCoins,
                studyLevel: profile.studyLevel
            )
            try await recordRepository.appendRecord(record)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
