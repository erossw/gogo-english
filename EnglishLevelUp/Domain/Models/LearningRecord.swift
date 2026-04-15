import Foundation

struct LearningRecord: Identifiable, Equatable {
    let id: UUID
    let date: Date
    let studiedWordCount: Int
    let correctCount: Int
    let incorrectCount: Int
    let earnedXP: Int
    let earnedCoins: Int
    let studyLevel: StudyLevel
}
