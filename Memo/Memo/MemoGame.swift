
import Foundation

struct MemoGame<CardContent> where CardContent: Equatable {

    private(set) var cards: [Card]

    // Индекс первой открытой, ещё не найденной карты.
    private var firstFaceUpCardIndex: Int? = nil

    init(
        numberOfPairsOfCards: Int,
        cardContentFactory: (Int) -> CardContent
    ) {

        cards = []

        for pairIndex in 0..<max(2, numberOfPairsOfCards) {

            let content = cardContentFactory(pairIndex)

            cards.append(
                Card(
                    content: content,
                    id: "\(pairIndex)-a"
                )
            )

            cards.append(
                Card(
                    content: content,
                    id: "\(pairIndex)-b"
                )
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

        // Нельзя выбирать уже открытую или найденную карту.
        guard !cards[chosenIndex].isFaceUp,
              !cards[chosenIndex].isMatched else {
            return .ignored
        }

        // Если первая карта уже открыта, сравниваем её со второй.
        if let firstIndex = firstFaceUpCardIndex {

            let firstWasSeen = cards[firstIndex].hasBeenSeen
            let secondWasSeen = cards[chosenIndex].hasBeenSeen

            // Открываем вторую карту.
            cards[chosenIndex].isFaceUp = true

            // Запоминаем, что обе карты уже показывались.
            cards[firstIndex].hasBeenSeen = true
            cards[chosenIndex].hasBeenSeen = true

            // Проверяем совпадение.
            if cards[firstIndex].content == cards[chosenIndex].content {

                cards[firstIndex].isMatched = true
                cards[chosenIndex].isMatched = true

                firstFaceUpCardIndex = nil

                return .match

            } else {

                firstFaceUpCardIndex = nil

                if firstWasSeen || secondWasSeen {
                    return .repeatMismatch
                } else {
                    return .mismatch
                }
            }

        } else {

            // Первой карты нет:
            // закрываем предыдущие несовпавшие карты.
            for index in cards.indices {

                if !cards[index].isMatched {
                    cards[index].isFaceUp = false
                }
            }

            // Открываем выбранную карту.
            cards[chosenIndex].isFaceUp = true
            cards[chosenIndex].hasBeenSeen = true

            // Запоминаем её индекс.
            firstFaceUpCardIndex = chosenIndex

            return .firstCard
        }
    }

    // Перемешивание карт.
    mutating func shuffle() {

        cards.shuffle()

        for index in cards.indices {

            if !cards[index].isMatched {
                cards[index].isFaceUp = false
            }
        }

        firstFaceUpCardIndex = nil
    }

    // Показать все карты.
    mutating func revealAll() {

        for index in cards.indices {
            cards[index].isFaceUp = true
        }

        firstFaceUpCardIndex = nil
    }

    // Закрыть ненайденные карты.
    mutating func hideUnmatched() {

        for index in cards.indices {

            if !cards[index].isMatched {
                cards[index].isFaceUp = false
            }
        }

        firstFaceUpCardIndex = nil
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
