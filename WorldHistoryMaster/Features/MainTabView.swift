import SwiftUI

struct MainTabView: View {

    @State private var selectedTab: Tab = .home

    enum Tab: Int {
        case home, study, timeline, quiz, myPage
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("홈",        systemImage: "house.fill") }
                .tag(Tab.home)

            StudyView()
                .tabItem { Label("학습",       systemImage: "book.fill") }
                .tag(Tab.study)

            TimelineView()
                .tabItem { Label("타임라인",   systemImage: "calendar") }
                .tag(Tab.timeline)

            QuizView()
                .tabItem { Label("퀴즈",       systemImage: "questionmark.circle.fill") }
                .tag(Tab.quiz)

            MyPageView()
                .tabItem { Label("마이페이지", systemImage: "person.fill") }
                .tag(Tab.myPage)
        }
        .tint(Color.hmPrimary)
    }
}
