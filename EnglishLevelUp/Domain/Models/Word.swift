import Foundation

struct Word: Identifiable, Codable, Equatable {
    let id: String
    let english: String
    let korean: String
    let level: StudyLevel
    let imageName: String?
}
