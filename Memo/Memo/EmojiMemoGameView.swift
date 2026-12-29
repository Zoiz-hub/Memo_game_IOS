
import SwiftUI

struct EmojiMemoGameView: View {

    @ObservedObject var viewModel: EmojiMemoGame

    @State private var screen: Screen = .themes
    @State private var selectedTheme = GameTheme.all[0]
    @State private var selectedPairs = 8

    private enum Screen {
        case themes
        case game
        case rules
    }

    var body: some View {
        ZStack {
            viewModel.theme.background
                .ignoresSafeArea()

            switch screen {
            case .themes:
                themeSelection

            case .game:
                gameScreen

            case .rules:
                rulesScreen
            }
        }
        .preferredColorScheme(.light)
    }

    // MARK: - Экран выбора темы

    private var themeSelection: some View {
        ScrollView {
            VStack(spacing: 20) {

                Text("Emoji Memo")
                    .font(.largeTitle.bold())

                Text("Выберите тему и сложность")
                    .font(.headline)

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 145))],
                    spacing: 12
                ) {
                    ForEach(GameTheme.all) { theme in
                        Button {
                            selectedTheme = theme
                        } label: {
                            VStack(spacing: 10) {

                                ZStack {
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(theme.cardBack)
                                        .frame(height: 95)

                                    Text(theme.cardBackEmoji)
                                        .font(.system(size: 42))

                                    PieFragment(fraction: theme.pieFraction)
                                        .fill(theme.accent.opacity(0.9))
                                        .frame(width: 34, height: 34)
                                        .offset(x: 48, y: 29)
                                }

                                Text(theme.name)
                                    .font(.headline)

                                if selectedTheme.id == theme.id {
                                    Label(
                                        "Выбрана",
                                        systemImage: "checkmark.circle.fill"
                                    )
                                    .font(.caption.bold())
                                    .foregroundStyle(theme.accent)
                                }
                            }
                            .padding(10)
                            .background(
                                .white.opacity(0.7),
                                in: RoundedRectangle(cornerRadius: 20)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(
                                        selectedTheme.id == theme.id
                                        ? theme.accent : .clear,
                                        lineWidth: 3
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Сложность")
                        .font(.headline)

                    Picker(
                        "Количество пар",
                        selection: $selectedPairs
                    ) {
                        Text("8 пар").tag(8)
                        Text("12 пар").tag(12)
                        Text("24 пары").tag(24)
                    }
                    .pickerStyle(.segmented)
                }

                HStack(spacing: 12) {

                    Button {
                        selectedTheme = GameTheme.all.randomElement()!

                        viewModel.startNewGame(
                            theme: selectedTheme,
                            pairs: selectedPairs
                        )

                        screen = .game

                    } label: {
                        Label(
                            "Случайная тема",
                            systemImage: "shuffle"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        viewModel.startNewGame(
                            theme: selectedTheme,
                            pairs: selectedPairs
                        )

                        screen = .game

                    } label: {
                        Text("Начать игру")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }

                Button {
                    viewModel.startNewGame(
                        theme: selectedTheme,
                        pairs: Int.random(in: 2...5)
                    )

                    screen = .game

                } label: {
                    Label(
                        "Быстрая игра: случайно 2–5 пар",
                        systemImage: "dice"
                    )
                }
                .buttonStyle(.bordered)

                Button("Правила игры") {
                    screen = .rules
                }
                .font(.subheadline)
            }
            .padding()
            .frame(maxWidth: 650)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Игровой экран

    private var gameScreen: some View {
        GeometryReader { geometry in

            VStack(spacing: 8) {

                HStack(alignment: .center) {
                    Button {
                        screen = .themes
                    } label: {
                        Label(
                            "Темы",
                            systemImage: "chevron.left"
                        )
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(viewModel.theme.name)
                            .font(.headline)

                        Text("Счёт: \(viewModel.score)")
                            .font(.subheadline.bold())
                    }
                }

                HStack {
                    Label(
                        "\(viewModel.matchedPairs)/\(viewModel.pairCount) пар",
                        systemImage: "checkmark.circle"
                    )

                    Spacer()

                    Text("Подсказки: \(viewModel.hintsRemaining)")
                }
                .font(.caption)

                ScrollView {
                    LazyVGrid(
                        columns: gridColumns(for: geometry.size),
                        spacing: 7
                    ) {
                        ForEach(viewModel.cards) { card in

                            CardView(
                                card: card,
                                theme: viewModel.theme
                            )
                            .aspectRatio(0.72, contentMode: .fit)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                handleCardTap(card)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                if viewModel.isGameOver {
                    Text("🎉 Отлично! Все пары найдены.")
                        .font(.headline)
                }

                HStack(spacing: 8) {

                    Button {
                        viewModel.startNewGame()
                    } label: {
                        Label(
                            "Новая игра",
                            systemImage: "arrow.clockwise"
                        )
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        viewModel.shuffle()
                    } label: {
                        Label(
                            "Перемешать",
                            systemImage: "shuffle"
                        )
                    }
                    .buttonStyle(.bordered)

                    Button {
                        viewModel.useHint()
                    } label: {
                        Label(
                            "Подсказка",
                            systemImage: "lightbulb"
                        )
                    }
                    .buttonStyle(.bordered)
                    .disabled(
                        viewModel.hintsRemaining == 0 ||
                        viewModel.isShowingHint ||
                        viewModel.isGameOver
                    )
                }
                .font(.caption)

                Button("Правила") {
                    screen = .rules
                }
                .font(.caption)
            }
            .padding(
                geometry.size.width < 500 ? 8 : 16
            )
        }
    }

    // MARK: - Обработка нажатия карточки

    private func handleCardTap(_ card: MemoGame<String>.Card) {

        guard !viewModel.isShowingHint else {
            return
        }

        guard !viewModel.isGameOver else {
            return
        }

        guard !card.isMatched else {
            return
        }

        guard !card.isFaceUp else {
            return
        }

        viewModel.choose(card)
    }

    // MARK: - Расположение карточек

    private func gridColumns(for size: CGSize) -> [GridItem] {

        let count = viewModel.cards.count

        let columns: Int

        if size.width > size.height {
            columns = min(
                count,
                count <= 10 ? 5 : count <= 24 ? 8 : 12
            )
        } else {
            columns = count <= 10 ? 3 : count <= 24 ? 4 : 6
        }

        return Array(
            repeating: GridItem(.flexible(), spacing: 7),
            count: columns
        )
    }

    // MARK: - Экран правил

    private var rulesScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                HStack {
                    Button("Назад") {
                        screen = .game
                    }

                    Spacer()

                    Text("Правила игры")
                        .font(.title2.bold())
                }

                Text("Цель игры")
                    .font(.headline)

                Text(
                    "Найдите все пары одинаковых эмоджи. " +
                    "Нажимайте на карточки, чтобы открыть их."
                )

                Text("Начисление очков")
                    .font(.headline)

                Text(
                    "За каждую найденную пару начисляется 2 очка. " +
                    "Если открыть ранее увиденную карту и она не " +
                    "совпадёт с открытой картой, снимается 1 очко."
                )

                Text("Подсказка")
                    .font(.headline)

                Text(
                    "В каждой игре доступна одна подсказка. " +
                    "Она открывает все карты на одну секунду, " +
                    "затем закрывает ненайденные пары. " +
                    "Использование подсказки снимает 5 очков."
                )

                Text("Управление")
                    .font(.headline)

                Text(
                    "«Новая игра» начинает игру с текущей темой " +
                    "и сложностью. «Перемешать» меняет расположение " +
                    "карт. Тему и сложность можно изменить на экране выбора."
                )

                Text("Темы")
                    .font(.headline)

                Text(
                    "Каждая тема меняет набор эмоджи, фон экрана, " +
                    "оформление рубашки карт и цветной фрагмент " +
                    "круговой диаграммы."
                )
            }
            .padding()
            .frame(maxWidth: 650, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Отображение карточки

private struct CardView: View {

    let card: MemoGame<String>.Card
    let theme: GameTheme

    var body: some View {
        ZStack {

            RoundedRectangle(cornerRadius: 12)
                .fill(
                    card.isFaceUp || card.isMatched
                    ? Color.white
                    : theme.cardBack
                )

            if card.isFaceUp || card.isMatched {

                Text(card.content)
                    .font(.system(size: 48))
                    .minimumScaleFactor(0.35)
                    .lineLimit(1)

            } else {

                VStack(spacing: 2) {
                    Text(theme.cardBackEmoji)
                        .font(.system(size: 28))

                    Text("MEMO")
                        .font(
                            .system(
                                size: 8,
                                weight: .black,
                                design: .rounded
                            )
                        )
                }
                .foregroundStyle(.white.opacity(0.9))
            }

            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    theme.accent.opacity(0.65),
                    lineWidth: 2
                )
        }
        .opacity(card.isMatched ? 0.55 : 1)
    }
}

// MARK: - Фрагмент круговой диаграммы

private struct PieFragment: Shape {

    var fraction: CGFloat

    func path(in rect: CGRect) -> Path {

        var path = Path()

        let center = CGPoint(
            x: rect.midX,
            y: rect.midY
        )

        let radius = min(rect.width, rect.height) / 2

        path.move(to: center)

        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(-90),
            endAngle: .degrees(-90 + 360 * fraction),
            clockwise: false
        )

        path.closeSubpath()

        return path
    }
}
