import UIKit

final class ViewController: UIViewController {
    private let dynamicIslandPlaque = DynamicIslandPlaqueView()
    private let helloLabel = UILabel()
    private let glassCard = LiquidGlassView(frame: .zero)
    private let glassTitleLabel = UILabel()
    private let glassDescriptionLabel = UILabel()

    private let meowButton = UIButton(type: .system)
    private let helloButton = UIButton(type: .system)
    private let glassButton = UIButton(type: .system)
    private let colorButton = UIButton(type: .system)

    private var isGlassEnabled = true
    private var backgroundIndex = 0
    private let backgroundColors: [UIColor] = [
        .systemBackground,
        .secondarySystemBackground,
        .systemGray6,
        UIColor(red: 0.93, green: 0.90, blue: 1.00, alpha: 1.0),
        UIColor(red: 0.88, green: 0.96, blue: 0.94, alpha: 1.0)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = backgroundColors[backgroundIndex]
        view.insertSubview(dynamicIslandPlaque, at: 0)

        setupLabels()
        setupButtons()
        setupGlassCard()

        let stack = UIStackView(arrangedSubviews: [
            helloLabel,
            glassCard,
            meowButton,
            helloButton,
            glassButton,
            colorButton
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.backgroundColor = .clear
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            // This width constraint also works on iOS 14, before contentLayoutGuide.
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -12),
            stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            glassCard.heightAnchor.constraint(equalToConstant: 132)
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        dynamicIslandPlaque.layoutForDynamicIsland(in: view)
    }

    private func setupLabels() {
        helloLabel.text = "hello"
        helloLabel.textAlignment = .center
        helloLabel.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        helloLabel.textColor = .label

        glassTitleLabel.text = "Liquid Glass lab"
        glassTitleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        glassTitleLabel.textColor = .label

        glassDescriptionLabel.text = "Blur, tint и несколько тестовых функций"
        glassDescriptionLabel.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        glassDescriptionLabel.textColor = .secondaryLabel
        glassDescriptionLabel.numberOfLines = 0
    }

    private func setupGlassCard() {
        let glassStack = UIStackView(arrangedSubviews: [glassTitleLabel, glassDescriptionLabel])
        glassStack.axis = .vertical
        glassStack.spacing = 8
        glassStack.translatesAutoresizingMaskIntoConstraints = false
        glassCard.contentView.addSubview(glassStack)

        NSLayoutConstraint.activate([
            glassStack.topAnchor.constraint(equalTo: glassCard.contentView.topAnchor, constant: 18),
            glassStack.leadingAnchor.constraint(equalTo: glassCard.contentView.leadingAnchor, constant: 18),
            glassStack.trailingAnchor.constraint(equalTo: glassCard.contentView.trailingAnchor, constant: -18),
            glassStack.bottomAnchor.constraint(equalTo: glassCard.contentView.bottomAnchor, constant: -18)
        ])
    }

    private func setupButtons() {
        configureButton(meowButton, title: "Meow!", color: .systemPurple, action: #selector(meowButtonTapped))
        configureButton(helloButton, title: "Нажми меня", color: .systemBlue, action: #selector(helloButtonTapped))
        configureButton(glassButton, title: "Glass: включен", color: .darkGray, action: #selector(glassButtonTapped))
        configureButton(colorButton, title: "Сменить фон", color: .systemTeal, action: #selector(colorButtonTapped))
    }

    private func configureButton(_ button: UIButton, title: String, color: UIColor, action: Selector) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        button.backgroundColor = color
        button.layer.cornerRadius = 14
        button.addTarget(self, action: action, for: .touchUpInside)
        button.heightAnchor.constraint(equalToConstant: 48).isActive = true
    }

    @objc private func meowButtonTapped() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
        showAlert(title: "Meow!", message: "Тестовая функция сработала 🐾")
    }

    @objc private func helloButtonTapped() {
        showAlert(title: "hello", message: "Кнопка нажата!")
    }

    @objc private func glassButtonTapped() {
        isGlassEnabled.toggle()
        glassCard.setGlassEnabled(isGlassEnabled)
        glassButton.setTitle(isGlassEnabled ? "Glass: включен" : "Glass: выключен", for: .normal)

        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    @objc private func colorButtonTapped() {
        backgroundIndex = (backgroundIndex + 1) % backgroundColors.count
        let newColor = backgroundColors[backgroundIndex]
        UIView.animate(withDuration: 0.25) {
            self.view.backgroundColor = newColor
        }

        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
