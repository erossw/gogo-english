import SwiftUI

struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    private let onCompleted: () -> Void

    init(viewModel: OnboardingViewModel, onCompleted: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCompleted = onCompleted
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome to English Level Up")
                .font(.title2.weight(.bold))
            Text("사용할 닉네임을 입력해 주세요.")
                .foregroundStyle(.secondary)

            TextField("Nickname", text: $viewModel.nickname)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .onChange(of: viewModel.nickname) { _ in
                    viewModel.enforceNicknameLimit()
                }

            Text("\(viewModel.nickname.count)/\(OnboardingViewModel.maxNicknameLength)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Button(viewModel.isSaving ? "Saving..." : "Start Level Test") {
                Task {
                    if await viewModel.submit() {
                        onCompleted()
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canSubmit || viewModel.isSaving)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }
        }
        .padding(24)
        .navigationTitle("Onboarding")
    }
}
