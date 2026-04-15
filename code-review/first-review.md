코드 리뷰 — EnglishLevelUp iOS
전체 평가
잘 된 점: Clean Architecture(Domain / Data / Presentation) 분리가 명확하고, Protocol 기반 Repository 패턴으로 서버 확장 시 교체가 쉬운 구조입니다. @Observable + SwiftData + SwiftUI를 모던하게 조합했고, AppRouter를 통한 라우팅 중앙화도 좋습니다.

버그 (반드시 수정)
1. LevelTestUseCase.evaluate() — 삼항 연산자가 양쪽 다 .beginner
LevelTestUseCase.swift:18

// 현재 — 항상 .beginner를 반환 (삼항 연산자 의미 없음)
return beginnerScore >= 3 ? .beginner : .beginner
beginner 점수가 낮으면 어떤 레벨을 줄지 의도를 명확히 해야 합니다. 아마도:

return .beginner  // 삼항 제거 (또는 다른 fallback 레벨 정의)
2. LocalUserRepository — ModelContext를 백그라운드 스레드에서 접근할 위험
LocalUserRepository.swift:11

ModelContext는 thread-safe하지 않으며, 반드시 생성된 스레드(대개 main actor)에서만 사용해야 합니다. async throws 함수들이 호출 컨텍스트에 따라 다른 스레드에서 실행될 수 있습니다.

// 수정: 클래스 전체를 @MainActor로 격리
@MainActor
final class LocalUserRepository: UserRepositoryProtocol { ... }
LocalLearningRecordRepository도 동일하게 적용 필요.

3. AppError.persistenceFailed — associated value가 무시됨
AppError.swift:13

case .persistenceFailed(let file):
    return "저장에 실패했어요. 다시 시도해 주세요."  // file 미사용
let file을 쓰지 않으니 _로 바꾸거나, 아예 associated value를 제거해야 합니다.

설계 이슈
4. AppRouter — push()와 reset() 혼용
AppRouter.swift:25

현재 코드에서 push()는 선언은 되어 있지만 실제로 사용되지 않습니다. Onboarding → LevelTest 전환도 push(.levelTest)를 쓰고 있지만, LevelTest → Home은 reset(to: .home)을 씁니다. rootRoute와 NavigationPath를 동시에 관리하는 방식이 혼재되어 있어 흐름 추적이 어렵습니다.

MVP 수준에서는 NavigationPath를 완전히 제거하고 rootRoute만으로 화면 전환을 단일화하는 것이 단순합니다.

5. RootView.bootstrapIfNeeded() — 매 View 생성 시 ViewModel 재생성 가능성
RootView.swift:29

destination(for:) 함수 안에서 매번 DependencyFactory로 Repository와 ViewModel을 생성합니다. @State로 ViewModel을 들고 있어 View 자체가 재생성되지 않으면 괜찮지만, NavigationStack의 경로 변경 시 불필요한 인스턴스가 생성될 수 있습니다.

ViewModel을 @State가 아닌 @Environment나 상위에서 생성해 내려주는 방식도 고려할 수 있습니다.

6. 단어 학습 화면 미구현
HomeView에 학습 시작 진입점이 없습니다. words_beginner.json 등 데이터는 있지만, WordRepository / WordStudyUseCase / WordStudyView가 전혀 없습니다. 앱의 핵심 기능이므로 MVP 범위 내 구현이 필요합니다.

7. XP / 레벨업 로직 없음
GameConstants.swift에 초기값만 있고, 실제 XP 적립이나 레벨업 계산 로직이 없습니다. LearningRecord.earnedXP, earnedCoins가 어떻게 계산되는지 정의가 없어 HomeView의 표시 데이터가 고정값이 될 수 있습니다.

테스트 이슈
8. ViewModel 테스트 없음
HomeViewModel, OnboardingViewModel, LevelTestViewModel에 대한 유닛 테스트가 없습니다. Mock Repository를 주입할 수 있는 Protocol 기반 구조가 이미 갖춰져 있으므로 테스트 추가가 용이합니다.

9. LocalLevelTestRepositoryTests — 실제 번들 파일 미검증
LocalLevelTestRepositoryTests.swift:6

인라인 JSON으로만 디코딩 테스트를 하고, 실제 level_test_questions.json 번들 파일을 읽는 통합 테스트가 없습니다. 파일이 번들에 포함되지 않으면 런타임에서야 에러가 납니다.

UX 이슈 (초등학생 대상)
10. 레벨 테스트 — 정답 피드백 없음
LevelTestView.swift

선택지를 고르고 "Next"를 누르면 맞았는지 틀렸는지 피드백 없이 바로 넘어갑니다. 초등학생 대상 학습 앱이므로 최소한 정답/오답 표시가 필요합니다.

11. 온보딩 — 닉네임 길이 제한 없음
OnboardingViewModel.swift:16

canSubmit이 공백만 체크하고 최대 길이 제한이 없습니다.