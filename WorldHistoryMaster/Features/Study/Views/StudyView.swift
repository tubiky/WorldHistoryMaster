import SwiftUI

struct StudyView: View {

    @StateObject private var vm = StudyViewModel()
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 검색 바
                SearchBar(text: $vm.searchQuery, isFocused: $isSearchFocused)
                    .padding(.horizontal)
                    .padding(.bottom, 8)

                // 시대 필터 스크롤
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "전체", isSelected: vm.selectedEra == nil) {
                            vm.selectedEra = nil
                        }
                        ForEach(Era.allCases) { era in
                            FilterChip(title: era.shortLabel, isSelected: vm.selectedEra == era) {
                                vm.selectedEra = era
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)

                // 테마 필터 스크롤
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "전체 테마", isSelected: vm.selectedTheme == nil) {
                            vm.selectedTheme = nil
                        }
                        ForEach(vm.availableThemes) { theme in
                            FilterChip(title: theme.rawValue, isSelected: vm.selectedTheme == theme) {
                                vm.selectedTheme = theme
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 12)

                // 콘텐츠 목록
                List {
                    ForEach(vm.filteredContents) { content in
                        NavigationLink(destination: StudyDetailView(content: content)) {
                            ContentCardView(content: content) {
                                vm.toggleBookmark(content)
                            }
                        }
                        .listRowBackground(Color.hmBackground)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    }
                }
                .listStyle(.plain)
                .background(Color.hmBackground)
                .scrollDismissesKeyboard(.immediately)
                .onAppear { vm.load() }   // 상세 화면에서 돌아올 때 완료/즐겨찾기 상태 갱신
            }
            .dismissKeyboardOnTapOutside()   // 검색창 밖을 터치하면 키보드 내림
            .background(Color.hmBackground.ignoresSafeArea())
            .navigationTitle("학습")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: FlashcardView(contents: vm.filteredContents)) {
                        Label("플래시카드", systemImage: "rectangle.on.rectangle")
                    }
                }
            }
        }
        .task { vm.load() }
    }
}

// MARK: - SearchBar

private struct SearchBar: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("인물, 사건, 연도 검색", text: $text)
                .focused(isFocused)
                .submitLabel(.search)
                .onSubmit { isFocused.wrappedValue = false }
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.gray)
                }
            }
        }
        .padding(10)
        .background(Color.hmSurface)
        .cornerRadius(12)
    }
}

// MARK: - FilterChip

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(isSelected ? Color.hmPrimary : Color.hmSurface)
            .foregroundColor(isSelected ? .white : .hmTextPrimary)
            .cornerRadius(20)
    }
}
