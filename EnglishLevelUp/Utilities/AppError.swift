import Foundation

enum AppError: LocalizedError {
    case contentLoadFailed(String)
    case persistenceFailed(String)
    case profileNotFound

    var errorDescription: String? {
        switch self {
        case .contentLoadFailed(let file):
            return "학습 데이터를 불러올 수 없어요 (\(file))"
        case .persistenceFailed:
            return "저장에 실패했어요. 다시 시도해 주세요."
        case .profileNotFound:
            return "프로필을 찾을 수 없어요."
        }
    }
}
