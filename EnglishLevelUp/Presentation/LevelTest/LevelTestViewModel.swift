import Foundation
import Observation

@Observable
final class LevelTestViewModel {
    var questions: [LevelTestQuestion] = []
    var currentIndex = 0
    var selectedOption: String?
    var errorMessage: String?
    var isLoading = false

    private var answers: [LevelTestAnswer] = []
    private let useCase: LevelTestUseCase
    private let userRepository: any UserRepositoryProtocol
    private let levelTestRepository: any LevelTestRepositoryProtocol

    init(
        userRepository: any UserRepositoryProtocol,
        levelTestRepository: any LevelTestRepositoryProtocol,
        useCase: LevelTestUseCase = LevelTestUseCase()
    ) {
        self.userRepository = userRepository
        self.levelTestRepository = levelTestRepository
        self.useCase = useCase
    }

    var currentQuestion: LevelTestQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }
        return questions[currentIndex]
    }

    var feedbackMessage: String? {
        guard let question = currentQuestion, let selectedOption else { return nil }
        if selectedOption == question.answer {
            return "정답이에요!"
        }
        return "아쉬워요. 정답은 '\(question.answer)'예요."
    }

    var isCurrentSelectionCorrect: Bool? {
        guard let question = currentQuestion, let selectedOption else { return nil }
        return selectedOption == question.answer
    }

    var isLastQuestion: Bool {
        currentIndex == questions.count - 1
    }

    func loadQuestionsIfNeeded() async {
        guard questions.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let pool = try await levelTestRepository.fetchQuestions()
            questions = useCase.buildQuestions(from: pool)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func submitAnswer() async -> Bool {
        guard let question = currentQuestion, let selectedOption else { return false }

        answers.append(
            LevelTestAnswer(
                difficulty: question.difficulty,
                isCorrect: selectedOption == question.answer
            )
        )

        self.selectedOption = nil

        if isLastQuestion {
            do {
                let level = useCase.evaluate(answers: answers)
                try await userRepository.updateStudyLevel(level)
                try await userRepository.markLevelTestCompleted()
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        } else {
            currentIndex += 1
            return false
        }
    }
}
