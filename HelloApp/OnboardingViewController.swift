import UIKit

final class OnboardingViewController: UIViewController {
    private let taglineLabel = UILabel()
    private let continueButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        taglineLabel.text = "The minimalist TikTok\nand YouTube client, free\nfrom unnecessary clutter."
        taglineLabel.font = UIFont(name: "TimesNewRomanPS-BoldMT", size: 32)
            ?? .boldSystemFont(ofSize: 32)
        taglineLabel.textColor = .label
        taglineLabel.textAlignment = .center
        taglineLabel.numberOfLines = 0
        taglineLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(taglineLabel)

        continueButton.setTitle("Continue", for: .normal)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        continueButton.layer.cornerRadius = 33
        continueButton.clipsToBounds = true
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(continueButton)

        NSLayoutConstraint.activate([
            taglineLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 27
            ),
            taglineLabel.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -27
            ),
            taglineLabel.centerYAnchor.constraint(
                equalTo: view.centerYAnchor,
                constant: -16
            ),
            continueButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 56
            ),
            continueButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -56
            ),
            continueButton.bottomAnchor.constraint(
                equalTo: view.bottomAnchor,
                constant: -36
            ),
            continueButton.heightAnchor.constraint(equalToConstant: 66)
        ])
        updateAppearance()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateAppearance()
    }

    private func updateAppearance() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        continueButton.backgroundColor = isDark
            ? UIColor(white: 0.168, alpha: 1)
            : .black
        continueButton.layer.borderWidth = isDark ? 1 : 0
        continueButton.layer.borderColor = UIColor.white.cgColor
    }

    @objc private func continueTapped() {
        navigationController?.pushViewController(SignInViewController(), animated: true)
    }
}
