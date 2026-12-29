
import SwiftUI

struct GameTheme: Identifiable, Equatable {

    let id: String
    let name: String
    let background: Color
    let cardBack: Color
    let cardBackEmoji: String
    let accent: Color
    let pieFraction: CGFloat

    static let all: [GameTheme] = [

        GameTheme(
            id: "fruit",
            name: "Фрукты",
            background: Color(red: 1.0, green: 0.94, blue: 0.84),
            cardBack: Color(red: 0.95, green: 0.55, blue: 0.25),
            cardBackEmoji: "🍊",
            accent: Color(red: 0.82, green: 0.25, blue: 0.16),
            pieFraction: 0.28
        ),

        GameTheme(
            id: "animals",
            name: "Животные",
            background: Color(red: 0.88, green: 0.95, blue: 0.88),
            cardBack: Color(red: 0.28, green: 0.58, blue: 0.39),
            cardBackEmoji: "🐾",
            accent: Color(red: 0.12, green: 0.39, blue: 0.25),
            pieFraction: 0.48
        ),

        GameTheme(
            id: "space",
            name: "Космос",
            background: Color(red: 0.88, green: 0.89, blue: 0.99),
            cardBack: Color(red: 0.31, green: 0.34, blue: 0.68),
            cardBackEmoji: "🚀",
            accent: Color(red: 0.24, green: 0.22, blue: 0.58),
            pieFraction: 0.68
        )
    ]
}

@MainActor
final class EmojiMemoGame: ObservableObject {

    private let fruit = [
        "🍏", "🍎", "🍐", "🍊", "🍋", "🍉",
        "🍇", "🍓", "🍒", "🍑", "🥝", "🍍",
        "🥥", "🥑", "🍆", "🥕", "🌽", "🥔",
        "🍅", "🫐", "🥭", "🍈", "🍌", "🫒"
    ]

    private let animals = [
        "🐶", "🐱", "🐭", "🐹", "🐰", "🦊",
        "🐻", "🐼", "🐨", "🐯", "🦁", "🐸",
        "🐵", "🐔", "🐧", "🐦", "🦆", "🦉",
        "🐺", "🐗", "🐴", "🦄", "🐝", "🦋"
    ]

    private let space = [
        "🚀", "🪐", "🌍", "🌙", "⭐️", "☄️",
        "👽", "🛸", "🌌", "🛰️", "🌞", "🌠",
        "🌎", "🌏", "🌑", "🌒", "🌓", "🌔",
        "🌕", "🌖", "🌗", "🌘", "✨", "💫"
    ]

    @Published private var model: MemoGame<String>

    @Published var score = 0
    @Published var theme: GameTheme
    @Published var hintsRemaining = 1
    @Published var isShowingHint = false
    @Published var isGameOver = false
    @Published var pairCount: Int

    private var hintToken = UUID()

    init() {

        let randomPairs = Int.random(in: 2...5)

        pairCount = randomPairs
        theme = GameTheme.all.randomElement()!

        model = MemoGame(numberOfPairsOfCards: randomPairs) { index in
            ["🍏", "🍎", "🍐", "🍊", "🍋"][index % 5]
        }
    }

    var cards: [MemoGame<String>.Card> {
        model.cards
    }

    var matchedPairs: Int {
        cards.filter(\.isMatched).count / 2
    }

    private func emojis(for theme: GameTheme) -> [String] {

        switch theme.id {
        case "animals":
            return animals

        case "space":
            return space

        default:
            return fruit
        }
    }

    func startNewGame(
        theme: GameTheme? = nil,
        pairs: Int? = nil
    ) {

        // Отменяем предыдущую подсказку.
        hintToken = UUID()

        if let theme {
            self.theme = theme
        }

        if let pairs {
            pairCount = pairs
        }

        score = 0
        hintsRemaining = 1
        isShowingHint = false
        isGameOver = false

        let contents = emojis(for: self.theme)

        model = MemoGame(numberOfPairsOfCards: pairCount) { index in
            contents[index]
        }
    }

    func choose(_ card: MemoGame<String>.Card) {

        guard !isShowingHint,
              !isGameOver else {
            return
        }

        var updatedModel = model
        let result = updatedModel.choose(card)

        model = updatedModel

        switch result {

        case .match:
            score += 2

        case .repeatMismatch:
            score -= 1

        case .firstCard, .mismatch, .ignored:
            break
        }

        if model.cards.allSatisfy({ $0.isMatched }) {
            isGameOver = true
        }
    }

    func shuffle() {

        guard !isShowingHint else {
            return
        }

        var updatedModel = model
        updatedModel.shuffle()

        model = updatedModel
        isGameOver = false
    }

    func useHint() {

        guard hintsRemaining > 0,
              !isShowingHint,
              !isGameOver else {
            return
        }

        hintsRemaining = 0
        score -= 5
        isShowingHint = true

        let currentToken = UUID()
        hintToken = currentToken

        var updatedModel = model
        updatedModel.revealAll()

        model = updatedModel

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in

            guard let self,
                  self.hintToken == currentToken else {
                return
            }

            var updatedModel = self.model
            updatedModel.hideUnmatched()

            self.model = updatedModel
            self.isShowingHint = false
        }
    }
}
