import SwiftUI
import Charts

struct MyPageView: View {

    @EnvironmentObject private var appState: AppState
    @StateObject private var vm = MyPageViewModel()

    var body: some View {
        NavigationStack {
            List {
                // MARK: 종합 통계
                Section {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        OverallStatItem(value: "\(vm.streakInfo.currentStreak)", label: "연속 학습", icon: "flame.fill", color: .hmSecondary)
                        OverallStatItem(value: "\(vm.totalStudyDays)", label: "총 학습일", icon: "calendar", color: .hmPrimary)
                        OverallStatItem(value: "\(vm.totalStudyMinutes)", label: "총 학습(분)", icon: "clock.fill", color: .hmSuccess)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    .listRowBackground(Color.hmBackground)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        OverallStatItem(value: "\(vm.totalCompletedContents)", label: "완료 콘텐츠", icon: "checkmark.circle.fill", color: .hmPrimary)
                        OverallStatItem(value: "\(vm.quizTotalCount)", label: "퀴즈 풀이", icon: "questionmark.circle.fill", color: .hmSecondary)
                        OverallStatItem(value: "\(Int(vm.quizAccuracy * 100))%", label: "정답률", icon: "chart.bar.fill", color: vm.quizAccuracy >= 0.7 ? .hmSuccess : .hmError)
                    }
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                    .listRowBackground(Color.hmBackground)
                } header: {
                    Text("종합 통계")
                }

                // MARK: 주간 학습 통계
                Section {
                    WeeklyChartView(stats: vm.weeklyStats)
                        .frame(height: 180)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.hmBackground)
                } header: {
                    Text("주간 학습 통계")
                }

                // MARK: 시대별 완료율
                Section("시대별 완료율") {
                    ForEach(Era.allCases) { era in
                        EraProgressRow(era: era, progress: vm.eraProgress[era] ?? 0)
                    }
                }

                // MARK: 바로가기
                Section("학습 자료") {
                    NavigationLink(destination: BookmarkListView()) {
                        Label("즐겨찾기", systemImage: "star.fill")
                    }
                    NavigationLink(destination: WrongAnswerListView()) {
                        Label("오답 노트", systemImage: "doc.text")
                    }
                    NavigationLink(destination: BadgeView()) {
                        Label("획득 배지", systemImage: "rosette")
                    }
                }

                // MARK: 설정
                Section("설정") {
                    NavigationLink(destination: ProfileEditView()) {
                        HStack {
                            Label("프로필 수정", systemImage: "person.circle")
                            Spacer()
                            Text(appState.userProfile.nickname)
                                .font(.subheadline)
                                .foregroundColor(.hmTextSecond)
                        }
                    }


                    NavigationLink(destination: NotificationSettingsView()) {
                        Label("알림 설정", systemImage: "bell")
                    }
                    Toggle(isOn: .constant(false)) {
                        Label("다크 모드", systemImage: "moon.fill")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .background(Color.hmBackground.ignoresSafeArea())
            .navigationTitle("마이페이지")
            .navigationBarTitleDisplayMode(.large)
        }
        .task { await vm.load() }
    }
}

// MARK: - WeeklyChartView

private struct WeeklyChartView: View {
    let stats: WeeklyStats

    private let days = ["월", "화", "수", "목", "금", "토", "일"]

    var body: some View {
        Chart {
            ForEach(Array(stats.durations.enumerated()), id: \.offset) { idx, dur in
                BarMark(
                    x: .value("요일", days[idx]),
                    y: .value("학습 시간(분)", dur / 60)
                )
                .foregroundStyle(Color.hmPrimary.gradient)
                .cornerRadius(4)
            }
        }
        .padding()
    }
}

// MARK: - OverallStatItem

private struct OverallStatItem: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            Text(value)
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundColor(.hmTextPrimary)
            Text(label)
                .font(.caption2)
                .foregroundColor(.hmTextSecond)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.hmSurface)
        .cornerRadius(12)
    }
}

// MARK: - EraProgressRow

private struct EraProgressRow: View {
    let era: Era
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                EraTagView(era: era, style: .outlined)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.hmTextSecond)
            }
            ProgressView(value: progress)
                .tint(era.color)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - BookmarkListView

struct BookmarkListView: View {
    @State private var contents: [HistoryContent] = []
    private let repo = ContentRepository.shared

    var body: some View {
        Group {
            if contents.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "star.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("즐겨찾기가 비어있습니다")
                        .font(.headline)
                        .foregroundColor(.hmTextSecond)
                    Text("학습 콘텐츠에서 별 아이콘을 눌러\n즐겨찾기를 추가하세요.")
                        .font(.caption)
                        .foregroundColor(.hmTextSecond)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.hmBackground)
            } else {
                List {
                    ForEach(contents) { c in
                        NavigationLink(destination: StudyDetailView(content: c)) {
                            ContentCardView(content: c) {
                                repo.toggleBookmark(contentID: c.id)
                                contents = repo.fetchBookmarked()
                            }
                        }
                        .listRowBackground(Color.hmBackground)
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .background(Color.hmBackground)
            }
        }
        .navigationTitle("즐겨찾기")
        .task { contents = repo.fetchBookmarked() }
    }
}

// MARK: - WrongAnswerListView

struct WrongAnswerListView: View {
    @State private var questions: [QuizQuestion] = []
    @State private var showClearAlert = false
    private let quizRepo = QuizRepository.shared

    var body: some View {
        Group {
            if questions.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 48))
                        .foregroundColor(.hmSuccess)
                    Text("오답이 없습니다!")
                        .font(.headline)
                        .foregroundColor(.hmTextSecond)
                    Text("퀴즈를 풀고 틀린 문제가 여기에 표시됩니다.")
                        .font(.caption)
                        .foregroundColor(.hmTextSecond)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.hmBackground)
            } else {
                List {
                    ForEach(questions) { q in
                        WrongAnswerDetailRow(question: q)
                            .listRowBackground(Color.hmBackground)
                            .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .background(Color.hmBackground)
            }
        }
        .navigationTitle("오답 노트 (\(questions.count))")
        .toolbar {
            if !questions.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("초기화") { showClearAlert = true }
                        .foregroundColor(.hmError)
                }
            }
        }
        .alert("오답 기록 초기화", isPresented: $showClearAlert) {
            Button("취소", role: .cancel) {}
            Button("초기화", role: .destructive) {
                quizRepo.clearWrongAnswers()
                questions = []
            }
        } message: {
            Text("모든 오답 기록이 삭제됩니다. 계속하시겠습니까?")
        }
        .task { questions = quizRepo.fetchWrongAnswers() }
    }
}

private struct WrongAnswerDetailRow: View {
    let question: QuizQuestion
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 문제 유형 + 난이도
            HStack {
                Text(question.type == .ox ? "OX" : question.type == .multipleChoice ? "4지선다" : question.type.rawValue)
                    .font(.caption2.weight(.medium))
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(Color.hmPrimary.opacity(0.12))
                    .foregroundColor(.hmPrimary)
                    .cornerRadius(6)
                Text(question.difficulty.label)
                    .font(.caption2)
                    .foregroundColor(.hmTextSecond)
                Spacer()
                Button {
                    withAnimation { isExpanded.toggle() }
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            // 문제
            Text(question.question)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.hmTextPrimary)

            // 정답
            Label("정답: \(question.correctAnswer)", systemImage: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.hmSuccess)

            // 해설 (토글)
            if isExpanded {
                Text(question.explanation)
                    .font(.caption)
                    .foregroundColor(.hmTextSecond)
                    .lineSpacing(3)
                    .padding(10)
                    .background(Color.hmPrimary.opacity(0.05))
                    .cornerRadius(8)
            }
        }
        .padding(AppConstants.Layout.cardPadding)
        .cardStyle()
        .padding(.horizontal, 4)
    }
}

// MARK: - BadgeView

struct BadgeView: View {
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 20) {
                ForEach(Badge.allBadges) { badge in
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(badge.isEarned ? Color.hmSecondary.opacity(0.15) : Color.gray.opacity(0.1))
                                .frame(width: 72, height: 72)
                            Image(systemName: badge.isEarned ? "rosette" : "lock.fill")
                                .font(.system(size: 30))
                                .foregroundColor(badge.isEarned ? .hmSecondary : .gray)
                        }
                        Text(badge.title)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.hmTextPrimary)
                        Text(badge.description)
                            .font(.caption2)
                            .foregroundColor(.hmTextSecond)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                }
            }
            .padding()
        }
        .background(Color.hmBackground)
        .navigationTitle("배지")
    }
}

// MARK: - NotificationSettingsView

struct NotificationSettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var isEnabled: Bool = false
    @State private var reminderDate = Date()
    @State private var permissionGranted = false

    var body: some View {
        Form {
            Section {
                Toggle("학습 리마인더", isOn: $isEnabled)
                    .onChange(of: isEnabled) { _, newValue in
                        if newValue {
                            Task {
                                permissionGranted = await NotificationService.shared.requestAuthorization()
                                if !permissionGranted { isEnabled = false }
                            }
                        }
                        updateProfile()
                    }

                if isEnabled {
                    DatePicker("알림 시간", selection: $reminderDate, displayedComponents: .hourAndMinute)
                        .onChange(of: reminderDate) { _, _ in updateProfile() }
                }
            } header: {
                Text("매일 알림")
            } footer: {
                Text("설정한 시간에 학습 리마인더 알림을 보내드립니다.")
            }

            Section {
                HStack {
                    Text("스트릭 위기 알림")
                    Spacer()
                    Text("매일 22:00")
                        .font(.caption)
                        .foregroundColor(.hmTextSecond)
                }
            } footer: {
                Text("오늘 학습을 하지 않았을 때 22시에 알림을 보내드립니다.")
            }
        }
        .navigationTitle("알림 설정")
        .onAppear {
            let profile = appState.userProfile
            isEnabled = profile.isReminderEnabled
            var cal = Calendar.current
            cal.timeZone = .current
            reminderDate = cal.date(from: DateComponents(hour: profile.reminderHour, minute: profile.reminderMinute)) ?? Date()
        }
    }

    private func updateProfile() {
        let cal = Calendar.current
        var profile = appState.userProfile
        profile.isReminderEnabled = isEnabled
        profile.reminderHour = cal.component(.hour, from: reminderDate)
        profile.reminderMinute = cal.component(.minute, from: reminderDate)
        profile.save()
        appState.userProfile = profile

        if isEnabled {
            NotificationService.shared.scheduleDailyReminder(
                hour: profile.reminderHour,
                minute: profile.reminderMinute,
                nickname: profile.nickname
            )
        }
    }
}

// MARK: - ProfileEditView

struct ProfileEditView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var nickname: String = ""
    @State private var learningGoal: LearningGoal = .culture
    @State private var dailyTarget: Int = 20

    private let targetOptions = [10, 15, 20, 30, 45, 60]

    var body: some View {
        Form {
            Section("닉네임") {
                TextField("닉네임을 입력하세요", text: $nickname)
                    .textContentType(.nickname)
            }

            Section("학습 목표") {
                Picker("학습 목적", selection: $learningGoal) {
                    ForEach(LearningGoal.allCases, id: \.self) { goal in
                        Text(goal.rawValue).tag(goal)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("일일 학습 목표") {
                Picker("목표 시간(분)", selection: $dailyTarget) {
                    ForEach(targetOptions, id: \.self) { min in
                        Text("\(min)분").tag(min)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                Button("저장") {
                    var profile = appState.userProfile
                    profile.nickname = nickname.isEmpty ? "학습자" : nickname
                    profile.learningGoal = learningGoal
                    profile.dailyTargetMinutes = dailyTarget
                    profile.save()
                    appState.userProfile = profile
                    dismiss()
                }
                .frame(maxWidth: .infinity)
                .foregroundColor(.hmPrimary)
                .font(.headline)
            }
        }
        .navigationTitle("프로필 수정")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            let profile = appState.userProfile
            nickname = profile.nickname
            learningGoal = profile.learningGoal
            dailyTarget = profile.dailyTargetMinutes
        }
    }
}
