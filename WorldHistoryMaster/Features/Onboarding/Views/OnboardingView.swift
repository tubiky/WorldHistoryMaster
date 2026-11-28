import SwiftUI

struct OnboardingView: View {

    @EnvironmentObject private var appState: AppState
    @StateObject private var vm = OnboardingViewModel()

    var body: some View {
        ZStack {
            Color.hmBackground.ignoresSafeArea()

            TabView(selection: $vm.currentPage) {
                OnboardingPageView(
                    imageName:   "book.fill",
                    title:       "세계사, 쉽고 재미있게",
                    description: "플래시카드와 타임라인으로\n언제 어디서나 세계사를 학습하세요."
                ).tag(0)

                OnboardingPageView(
                    imageName:   "checkmark.seal.fill",
                    title:       "체계적인 시험 대비",
                    description: "시대별 퀴즈와 모의고사,\n오답 노트로 실력을 키우세요."
                ).tag(1)

                OnboardingPageView(
                    imageName:   "flame.fill",
                    title:       "매일 꾸준히, 스트릭",
                    description: "연속 학습 기록을 유지하며\n역사 마스터가 되어 보세요."
                ).tag(2)

                OnboardingSetupView(vm: vm).tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: vm.currentPage)

            // 페이지 인디케이터 + 버튼
            VStack {
                Spacer()
                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .fill(vm.currentPage == i ? Color.hmPrimary : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut, value: vm.currentPage)
                    }
                }
                .padding(.bottom, 12)

                if vm.currentPage < 3 {
                    PrimaryButton(title: "다음") {
                        withAnimation { vm.currentPage += 1 }
                    }
                    .padding(.horizontal, 24)
                } else {
                    PrimaryButton(title: "시작하기", isLoading: vm.isSaving) {
                        vm.complete(appState: appState)
                    }
                    .padding(.horizontal, 24)
                }
                Spacer().frame(height: 40)
            }
        }
    }
}

// MARK: - Slide Page

private struct OnboardingPageView: View {
    let imageName: String
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(.hmPrimary)
            Text(title)
                .font(.system(.title, design: .default, weight: .bold))
                .foregroundColor(.hmTextPrimary)
            Text(description)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.hmTextSecond)
                .padding(.horizontal, 40)
            Spacer()
            Spacer()
        }
    }
}

// MARK: - Setup Page

private struct OnboardingSetupView: View {
    @ObservedObject var vm: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("학습 설정")
                    .font(.system(.title2, design: .default, weight: .bold))
                    .foregroundColor(.hmTextPrimary)
                    .padding(.top, 48)

                // 닉네임
                VStack(alignment: .leading, spacing: 8) {
                    Text("닉네임")
                        .font(.headline)
                        .foregroundColor(.hmTextPrimary)
                    TextField("닉네임을 입력하세요", text: $vm.nickname)
                        .padding()
                        .background(Color.hmSurface)
                        .cornerRadius(12)
                }

                // 학습 목표
                VStack(alignment: .leading, spacing: 8) {
                    Text("학습 목표")
                        .font(.headline)
                        .foregroundColor(.hmTextPrimary)
                    HStack(spacing: 10) {
                        ForEach(LearningGoal.allCases, id: \.self) { goal in
                            Button(goal.rawValue) {
                                vm.selectedGoal = goal
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(vm.selectedGoal == goal ? Color.hmPrimary : Color.hmSurface)
                            .foregroundColor(vm.selectedGoal == goal ? .white : .hmTextPrimary)
                            .cornerRadius(12)
                            .font(.subheadline)
                        }
                    }
                }

                // 일일 목표 시간
                VStack(alignment: .leading, spacing: 8) {
                    Text("일일 학습 목표")
                        .font(.headline)
                        .foregroundColor(.hmTextPrimary)
                    HStack(spacing: 10) {
                        ForEach([10, 20, 30], id: \.self) { min in
                            Button("\(min)분") {
                                vm.dailyTargetMinutes = min
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(vm.dailyTargetMinutes == min ? Color.hmPrimary : Color.hmSurface)
                            .foregroundColor(vm.dailyTargetMinutes == min ? .white : .hmTextPrimary)
                            .cornerRadius(12)
                            .font(.subheadline)
                        }
                    }
                }

                Spacer().frame(height: 120)   // 하단 버튼 영역 확보
            }
            .padding(.horizontal, 24)
        }
    }
}
