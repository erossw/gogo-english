import Foundation

struct LevelTestUseCase {
    func buildQuestions(from pool: [LevelTestQuestion]) -> [LevelTestQuestion] {
        let beginner = pool.filter { $0.difficulty == .beginner }.shuffled().prefix(4)
        let intermediate = pool.filter { $0.difficulty == .intermediate }.shuffled().prefix(3)
        let advanced = pool.filter { $0.difficulty == .advanced }.shuffled().prefix(3)
        return Array(beginner + intermediate + advanced)
    }

    func evaluate(answers: [LevelTestAnswer]) -> StudyLevel {
        let beginnerScore = answers.filter { $0.difficulty == .beginner && $0.isCorrect }.count
        let intermediateScore = answers.filter { $0.difficulty == .intermediate && $0.isCorrect }.count
        let advancedScore = answers.filter { $0.difficulty == .advanced && $0.isCorrect }.count

        if advancedScore >= 2 { return .advanced }
        if intermediateScore >= 2 { return .intermediate }
        return beginnerScore >= 3 ? .beginner : .beginner
    }
}
