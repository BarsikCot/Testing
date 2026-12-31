import UIKit

final class OnboardingViewController: UIViewController {
    private let designView = PDFDesignScreenView(screen: .onboarding)
    private let continueButton = UIButton(type: .custom)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        designView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(designView)
        NSLayoutConstraint.activate([
            designView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            designView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            designView.topAnchor.constraint(equalTo: view.topAnchor),
            designView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        continueButton.accessibilityLabel = "Continue"
        continueButton.isAccessibilityElement = true
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        designView.addSubview(continueButton)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        designView.layoutIfNeeded()
        continueButton.frame = designView.frame(
            for: PDFDesign.continueButtonRect(isDark: isDark)
        )
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        view.setNeedsLayout()
    }

    private var isDark: Bool {
        return traitCollection.userInterfaceStyle == .dark
    }

    @objc private func continueTapped() {
        navigationController?.pushViewController(SignInViewController(), animated: true)
    }
}
