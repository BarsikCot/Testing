import UIKit

final class SignInViewController: UIViewController {
    private let cardView = UIView()
    private let titleLabel = UILabel()
    private let youtubeButton = UIButton(type: .system)
    private let tiktokButton = UIButton(type: .system)
    private let orLabel = UILabel()
    private let termsLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        titleLabel.text = "Sign In"
        titleLabel.font = .systemFont(ofSize: 24, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        cardView.layer.cornerRadius = 24
        cardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardView)

        configureSocialButton(
            youtubeButton,
            title: "Continue with YouTube",
            systemImage: "play.rectangle.fill"
        )
        youtubeButton.addTarget(self, action: #selector(youtubeTapped), for: .touchUpInside)
        cardView.addSubview(youtubeButton)

        orLabel.text = "OR"
        orLabel.font = .systemFont(ofSize: 7, weight: .medium)
        orLabel.textAlignment = .center
        orLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(orLabel)

        configureSocialButton(
            tiktokButton,
            title: "Continue with TikTok",
            systemImage: "music.note"
        )
        tiktokButton.addTarget(self, action: #selector(tiktokTapped), for: .touchUpInside)
        cardView.addSubview(tiktokButton)

        termsLabel.text = "By continuing, you agree to sign in to your account\nand allow certain actions to be performed on it."
        termsLabel.font = .systemFont(ofSize: 5)
        termsLabel.textAlignment = .center
        termsLabel.numberOfLines = 2
        termsLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(termsLabel)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: cardView.topAnchor, constant: -15),
            cardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cardView.widthAnchor.constraint(equalToConstant: 284),
            cardView.heightAnchor.constraint(equalToConstant: 150),
            cardView.leadingAnchor.constraint(
                greaterThanOrEqualTo: view.leadingAnchor,
                constant: 16
            ),
            cardView.trailingAnchor.constraint(
                lessThanOrEqualTo: view.trailingAnchor,
                constant: -16
            ),
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            youtubeButton.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 29),
            youtubeButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 17),
            youtubeButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -17),
            youtubeButton.heightAnchor.constraint(equalToConstant: 38),
            orLabel.topAnchor.constraint(equalTo: youtubeButton.bottomAnchor, constant: 4),
            orLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            orLabel.heightAnchor.constraint(equalToConstant: 7),
            tiktokButton.topAnchor.constraint(equalTo: orLabel.bottomAnchor, constant: 4),
            tiktokButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 17),
            tiktokButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -17),
            tiktokButton.heightAnchor.constraint(equalToConstant: 38),
            termsLabel.topAnchor.constraint(equalTo: tiktokButton.bottomAnchor, constant: 9),
            termsLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            termsLabel.widthAnchor.constraint(equalToConstant: 150),
            termsLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -9)
        ])
        updateAppearance()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateAppearance()
    }

    private func configureSocialButton(
        _ button: UIButton,
        title: String,
        systemImage: String
    ) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        button.setImage(
            UIImage(systemName: systemImage)?.withRenderingMode(.alwaysTemplate),
            for: .normal
        )
        button.tintColor = .white
        button.layer.cornerRadius = 8
        button.clipsToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
    }

    private func updateAppearance() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        cardView.backgroundColor = isDark ? .black : .white
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = isDark ? 0 : 0.12
        cardView.layer.shadowOffset = CGSize(width: 0, height: 8)
        cardView.layer.shadowRadius = 20
        tiktokButton.backgroundColor = isDark
            ? UIColor(white: 0.168, alpha: 1)
            : .black
        youtubeButton.backgroundColor = UIColor(red: 1, green: 0.2196, blue: 0.2353, alpha: 1)
        orLabel.textColor = isDark ? .white : .black
        termsLabel.textColor = isDark ? .white : .black
    }

    @objc private func youtubeTapped() {
        navigationController?.pushViewController(
            LoginViewController(provider: "YouTube"),
            animated: true
        )
    }

    @objc private func tiktokTapped() {
        navigationController?.pushViewController(
            LoginViewController(provider: "TikTok"),
            animated: true
        )
    }
}
