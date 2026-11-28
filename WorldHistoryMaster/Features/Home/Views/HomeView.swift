import SwiftUI

struct HomeView: View {

    @EnvironmentObject private var appState: AppState
    @StateObject private var vm = HomeViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Layout.sectionSpacing) {

                    // MARK: 오늘 학습 현황
                    HStack(alignment: .center, spacing: 24) {
                        ProgressRingView(
                            progress: vm.todayProgress,
                            label: "오늘 학습"
                        )
                        VStack(alignment: .leading, spacing: 8) {
                            Text("안녕하세요,\n\(appState.userProfile.nickname)님!")
                                .font(.system(.title3, design: .default, weight: .bold))
                                .foregroundColor(.hmTextPrimary)
                            StreakBadgeView(streak: vm.streak)
                            Text("\(vm.todayStudiedMinutes)분 / \(appState.userProfile.dailyTargetMinutes)분")
                                .font(.caption)
                                .foregroundColor(.hmTextSecond)
                        }
                        Spacer()
                    }
                    .padding(AppConstants.Layout.cardPadding)
                    .cardStyle()

                    // MARK: 오늘의 역사
                    if let todayFact = vm.todayFact {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeaderView(title: "📅 오늘의 역사")
                            Text(todayFact)
                                .font(.body)
                                .foregroundColor(.hmTextPrimary)
                                .padding(AppConstants.Layout.cardPadding)
                                .cardStyle()
                        }
                    }

                    // MARK: 오늘의 인물
                    if let person = vm.todayPerson {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeaderView(title: "👤 오늘의 인물")
                            TodayPersonCard(content: person)
                        }
                    }

                    // MARK: 최근 학습 단원
                    if !vm.recentContents.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeaderView(title: "📖 이어서 학습하기")
                            ForEach(vm.recentContents) { content in
                                NavigationLink(destination: StudyDetailView(content: content)) {
                                    ContentCardView(content: content)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // MARK: 스트릭 위기 경고
                    if vm.streak > 0 && vm.todayProgress == 0 {
                        HStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.title2)
                                .foregroundColor(.hmWarning)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("스트릭이 끊길 위기예요!")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.hmTextPrimary)
                                Text("오늘 학습하지 않으면 \(vm.streak)일 스트릭이 끊깁니다.")
                                    .font(.caption)
                                    .foregroundColor(.hmTextSecond)
                            }
                            Spacer()
                        }
                        .padding(AppConstants.Layout.cardPadding)
                        .background(Color.hmWarning.opacity(0.1))
                        .cornerRadius(AppConstants.Layout.cornerRadius)
                    }

                    // MARK: 패키지 배너 (인앱결제 유도)
                    PackageBannerView()
                }
                .padding(.horizontal, AppConstants.Layout.cardPadding)
                .padding(.bottom, 32)
            }
            .background(Color.hmBackground.ignoresSafeArea())
            .navigationTitle("히스토리마스터")
            .navigationBarTitleDisplayMode(.large)
        }
        .task { await vm.load() }
    }
}

// MARK: - TodayPersonCard

private struct TodayPersonCard: View {
    let content: HistoryContent

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .foregroundColor(.hmPrimary)
            VStack(alignment: .leading, spacing: 4) {
                EraTagView(era: content.era, style: .outlined)
                Text(content.title)
                    .font(.headline)
                    .foregroundColor(.hmTextPrimary)
                Text(content.summary)
                    .font(.caption)
                    .foregroundColor(.hmTextSecond)
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(AppConstants.Layout.cardPadding)
        .cardStyle()
    }
}

// MARK: - PackageBannerView

private struct PackageBannerView: View {
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("세계사도 함께 배워요!")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("미국·중국·일본사 패키지 출시")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
                Text("지금 둘러보기 →")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
            }
            Spacer()
            Image(systemName: "globe.asia.australia.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(AppConstants.Layout.cardPadding)
        .background(
            LinearGradient(
                colors: [Color.hmPrimary, Color.hmPrimary.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(AppConstants.Layout.cornerRadius)
    }
}
