import Foundation
import Combine

@MainActor
final class FlashcardViewModel: ObservableObject {

    @Published var deck: [HistoryContent]
    @Published var currentIndex: Int = 0
    @Published var isFlipped: Bool = false
    @Published var isDone: Bool = false
    @Published var knownCount: Int = 0
    @Published var unknownCount: Int = 0

    private var unknownCards: [HistoryContent] = []

    init(contents: [HistoryContent]) {
        self.deck = contents.shuffled()
    }

    func flip() {
        isFlipped.toggle()
    }

    func markKnown() {
        knownCount += 1
        advance()
    }

    func markUnknown() {
        unknownCards.append(deck[currentIndex])
        unknownCount += 1
        advance()
    }

    func reviewUnknown() {
        guard !unknownCards.isEmpty else { return }
        deck = unknownCards.shuffled()
        unknownCards = []
        currentIndex = 0
        isFlipped = false
        isDone = false
        knownCount = 0
        unknownCount = 0
    }

    private func advance() {
        isFlipped = false
        if currentIndex + 1 < deck.count {
            currentIndex += 1
        } else {
            isDone = true
        }
    }
}
