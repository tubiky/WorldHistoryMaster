import SwiftUI

struct TimelineView: View {

    @StateObject private var vm = TimelineViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 시대 필터
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "전체", isSelected: vm.selectedEra == nil) {
                            vm.setEra(nil)
                        }
                        ForEach(Era.allCases) { era in
                            FilterChip(title: era.shortLabel, isSelected: vm.selectedEra == era) {
                                vm.setEra(era)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)

                // 수평 스크롤 타임라인
                ScrollView(.horizontal, showsIndicators: false) {
                    TimelineTrack(events: vm.filteredEvents) { event in
                        vm.selectedEvent = event
                    }
                    .frame(height: 300)
                    .padding(.horizontal, 40)
                }

                // 선택된 이벤트 상세 팝업
                if let event = vm.selectedEvent {
                    EventPopupView(content: event) {
                        vm.selectedEvent = nil
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding()
                }

                Spacer()
            }
            .background(Color.hmBackground.ignoresSafeArea())
            .navigationTitle("타임라인")
            .navigationBarTitleDisplayMode(.large)
            .animation(.easeInOut(duration: AppConstants.Animation.standard), value: vm.selectedEvent?.id)
        }
        .task { vm.load() }
    }
}

// MARK: - TimelineTrack

private struct TimelineTrack: View {
    let events: [HistoryContent]
    let onSelect: (HistoryContent) -> Void

    var body: some View {
        ZStack(alignment: .leading) {
            // 가로 기준선
            Rectangle()
                .fill(Color.hmPrimary.opacity(0.3))
                .frame(height: 2)
                .frame(maxWidth: .infinity)
                .offset(y: 0)

            // 이벤트 핀들
            ForEach(Array(events.enumerated()), id: \.element.id) { idx, content in
                let offset = CGFloat(idx) * 120 + 20
                VStack(spacing: 4) {
                    Button {
                        onSelect(content)
                    } label: {
                        VStack(spacing: 4) {
                            Circle()
                                .fill(content.era.color)
                                .frame(width: 14, height: 14)
                                .overlay(Circle().stroke(.white, lineWidth: 2))
                                .shadow(radius: 2)

                            Text(content.yearLabel ?? "")
                                .font(.system(size: 9))
                                .foregroundColor(.hmTextSecond)
                                .fixedSize()

                            Text(content.title)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.hmTextPrimary)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .frame(width: 80)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .offset(x: offset)
            }
        }
        .frame(width: CGFloat(events.count) * 120 + 80)
    }
}

// MARK: - EventPopupView

private struct EventPopupView: View {
    let content: HistoryContent
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                EraTagView(era: content.era)
                if let year = content.yearLabel { Text(year).font(.caption).foregroundColor(.hmTextSecond) }
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.gray)
                }
            }
            Text(content.title)
                .font(.headline)
                .foregroundColor(.hmTextPrimary)
            Text(content.summary)
                .font(.caption)
                .foregroundColor(.hmTextSecond)
                .lineLimit(3)
            NavigationLink("상세 보기 →", destination: StudyDetailView(content: content))
                .font(.caption.weight(.semibold))
                .foregroundColor(.hmPrimary)
        }
        .padding(AppConstants.Layout.cardPadding)
        .cardStyle()
    }
}

// MARK: - FilterChip (재사용)

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    var body: some View {
        Button(title, action: action)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 14).padding(.vertical, 7)
            .background(isSelected ? Color.hmPrimary : Color.hmSurface)
            .foregroundColor(isSelected ? .white : .hmTextPrimary)
            .cornerRadius(20)
    }
}
