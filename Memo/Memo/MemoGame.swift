
import Foundation

struct MemoGame<CardContent> where CardContent: Equatable {

    private(set) var cards: [Card]

    init(numberOfPairsOfCards: Int,
         cardContentFactory: (Int) -> CardContent) {

        cards = []

        for pairIndex in 0..<max(2, numberOfPairsOfCards) {
            let content = cardContentFactory(pairIndex)

            cards.append(Card(
                content: content,
                id: "\(pairIndex)-a"
            ))

            cards.append(Card(
                content: content,
                id: "\(pairIndex)-b"
            ))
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

        // Получаем все открытые, но ещё не найденные карты
        let faceUpCards = cards.indices.filter {
            cards[$0].isFaceUp && !cards[$0].isMatched
        }

        // Если открыта ровно одна карта — сравниваем её с новой
        if faceUpCards.count == 1 {

            let firstIndex = faceUpCards[0]

            let firstWasSeen = cards[firstIndex].hasBeenSeen
            let secondWasSeen = cards[chosenIndex].hasBeenSeen

            if cards[firstIndex].content == cards[chosenIndex].content {

                // Совпадение
                cards[firstIndex].isMatched = true
                cards[chosenIndex].isMatched = true

                cards[firstIndex].hasBeenSeen = true
                cards[chosenIndex].hasBeenSeen = true

                cards[chosenIndex].isFaceUp = true

                return .match

            } else {

                // Несовпадение
                cards[firstIndex].hasBeenSeen = true
                cards[chosenIndex].hasBeenSeen = true

                cards[chosenIndex].isFaceUp = true

                if firstWasSeen || secondWasSeen {
                    return .repeatMismatch
                } else {
                    return .mismatch
                }
            }

        } else {

            // Если открыто две карты после несовпадения,
            // закрываем их перед следующим ходом.
            // Найденные пары при этом остаются открытыми.

            for index in cards.indices {
                if !cards[index].isMatched {
                    cards[index].isFaceUp = false
                }
            }

            // Открываем новую выбранную карту
            cards[chosenIndex].isFaceUp = true

            return .firstCard
        }
    }

    // Перемешивание карт
    mutating func shuffle() {
        cards.shuffle()

        for index in cards.indices {
            if !cards[index].isMatched {
                cards[index].isFaceUp = false
            }
        }
    }

    // Показать все карты
    mutating func revealAll() {
        for index in cards.indices {
            cards[index].isFaceUp = true
        }
    }

    // Закрыть ненайденные карты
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
