버그
1. WordStudyViewModel.completeSession() — XP가 항상 최대값으로 고정
WordStudyViewModel.swift:79

let reward = rewardUseCase.calculateSessionReward(
    correctCount: words.count,      // 항상 전체 정답 처리
    totalCount: words.count,
    streakHistory: Array(repeating: true, count: words.count)  // 항상 완벽 스트릭
)
현재 플래시카드 방식이라 정답/오답을 직접 입력받지 않아서 이렇게 된 것으로 보입니다. 이 경우 학습을 한 번만 해도 항상 최대 XP를 받게 됩니다.

두 가지 중 하나를 선택해야 합니다:

방법 A: 플래시카드 방식 유지 — 세션 완료 보상을 고정값(xpPerSessionComplete + coinPerSession)으로만 주고, calculateSessionReward 호출을 단순화
방법 B: O/X 방식 추가 — 뜻을 보고 나서 "알았어요 / 몰랐어요" 버튼으로 정답률 추적
MVP 범위에서는 방법 A가 더 적합합니다.

설계 이슈
2. RootView — homeViewModel.load() 중복 호출
RootView.swift:56

case .wordStudy:
    WordStudyView(viewModel: wordStudyViewModel) {
        Task { await homeViewModel.load() }   // ← 불필요
        router.navigate(to: .home)
    }
router.navigate(to: .home)으로 화면이 전환되면 HomeView가 새로 마운트되고, .task { await viewModel.load() }가 자동으로 실행됩니다. 클로저 안의 homeViewModel.load() 선호출은 불필요한 중복입니다.

// 수정
WordStudyView(viewModel: wordStudyViewModel) {
    router.navigate(to: .home)
}
3. LevelTestViewModel — 피드백이 보이는 상태에서 submitAnswer() 호출 시 응답 처리 순서
LevelTestViewModel.swift:61

func submitAnswer() async -> Bool {
    ...
    self.selectedOption = nil   // ← 피드백 즉시 사라짐
    
    if isLastQuestion {
        ...   // async 작업 (updateStudyLevel, markLevelTestCompleted)
    }
}
마지막 문제에서 "Finish Test" → selectedOption = nil → 피드백 즉시 소멸 → async 처리. 피드백을 보고 난 뒤 버튼을 누르는 거라 UX 흐름에는 문제없지만, 이미 답을 선택한 이후 "Next" 버튼을 누르는 순간 피드백이 사라지는 것이 부자연스러울 수 있습니다. 선택지 비활성화(disabled) 처리로 방어하는 것이 좋습니다:

ForEach(question.options, id: \.self) { option in
    Button { viewModel.selectedOption = option } label: { ... }
    .buttonStyle(.bordered)
    .disabled(viewModel.selectedOption != nil)  // 선택 후 재선택 불가
}
테스트 이슈
4. LevelTestViewModelTests — 모든 답이 "A"로 동일해 실제 판정 분기 미검증
LevelTestViewModelTests.swift:15

for _ in 0..<viewModel.questions.count {
    viewModel.selectedOption = "A"   // 모든 문제 정답
    _ = await viewModel.submitAnswer()
}
XCTAssertEqual(userRepository.updatedStudyLevel, .advanced)
advanced 3개 모두 맞히므로 .advanced가 맞지만, 틀린 답을 제출했을 때 .intermediate나 .beginner로 분기되는 케이스가 없습니다. 추가 테스트 케이스가 필요합니다:

func testEvaluateReturnsBeginnerWhenAdvancedAndIntermediateFailed() async { ... }
5. RewardUseCaseTests — XP 계산 의존 값이 하드코딩
RewardUseCaseTests.swift:13

XCTAssertEqual(reward.xp, 85)  // GameConstants 변경 시 자동으로 깨짐
GameConstants 상수가 변경되면 이 테스트가 이유 없이 실패합니다. 상수를 직접 참조하는 것이 좋습니다:

let expected = 5 * GameConstants.xpPerCorrectAnswer
    + GameConstants.xpPerSessionComplete
    + GameConstants.xpBonusStreak3
    + GameConstants.xpBonusStreak5
XCTAssertEqual(reward.xp, expected)
요약
이전 대비 아키텍처와 기능이 크게 개선되었습니다. 남은 핵심 항목은 두 가지입니다:

WordStudyViewModel.completeSession() XP 하드코딩 — 기능 오류
RootView 중복 load() 호출 — 불필요한 코드
나머지는 테스트 견고성 개선 수준입니다.