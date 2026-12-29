
import Foundation

struct MemoGame<CardContent> where CardContent: Equatable {

    private(set) var cards: [Card]

    init(
        numberOfPairsOfCards: Int,
        cardContentFactory: (Int) -> CardContent
    ) {
        cards = []

        for pairIndex in 0..<max(2, numberOfPairsOfCards) {
            let content = cardContentFactory(pairIndex)

            cards.append(
                Card(content: content, id: "\(pairIndex)-a")
            )

            cards.append(
                Card(content: content, id: "\(pairIndex)-b")
            )
        }

        cards.shuffle()
    }

    mutating func choose(_ card: Card) -> ChoiceResult {

        guard let chosenIndex = cards.firstIndex(
            where: { $0.id == card.id }
        ) else {
            return .ignored
        }

        guard !cards[chosenIndex].isMatched,
              !cards[chosenIndex].isFaceUp else {
            return .ignored
        }

        let faceUpCards = cards.indices.filter {
            cards[$0].isFaceUp && !cards[$0].isMatched
        }

        if faceUpCards.count == 1 {

            let firstIndex = faceUpCards[0]

            let firstWasSeen = cards[firstIndex].hasBeenSeen
            let secondWasSeen = cards[chosenIndex].hasBeenSeen

            cards[firstIndex].hasBeenSeen = true
            cards[chosenIndex].hasBeenSeen = true

            cards[chosenIndex].isFaceUp = true

            if cards[firstIndex].content == cards[chosenIndex].content {

                cards[firstIndex].isMatched = true
                cards[chosenIndex].isMatched = true

                return .match

            } else {

                if firstWasSeen || secondWasSeen {
                    return .repeatMismatch
                } else {
                    return .mismatch
                }
            }

        } else {

            // Закрываем предыдущие несовпавшие карты.
            // Найденные пары остаются открытыми.

            for index in cards.indices {
                if !cards[index].isMatched {
                    cards[index].isFaceUp = false
                }
            }

            // Открываем новую карту.
            cards[chosenIndex].isFaceUp = true

            return .firstCard
        }
    }

    mutating func shuffle() {
        cards.shuffle()

        for index in cards.indices {
            if !cards[index].isMatched {
                cards[index].isFaceUp = false
            }
        }
    }

    mutating func revealAll() {
        for index in cards.indices {
            cards[index].isFaceUp = true
        }
    }

    mutating func hideUnmatched() {
        for index in cards.indices {
            if !cards[index].isMatched {
                cards[index].isFaceUp = false
            }
        }
    }

    struct Card: Equatable, Identifiable {

        var isFaceUp = false
        var isMatched = false
        var hasBeenSeen = false

        let content: CardContent
        let id: String
    }

    enum ChoiceResult {
        case ignored
        case firstCard
        case match
        case mismatch
        case repeatMismatch
    }
}
