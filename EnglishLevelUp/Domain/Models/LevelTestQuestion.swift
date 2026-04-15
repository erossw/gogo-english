import Foundation

struct LevelTestQuestion: Identifiable, Codable, Equatable {
    let id: String
    let question: String
    let options: [String]
    let answer: String
    let difficulty: StudyLevel
}
