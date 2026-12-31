import UIKit

final class SignInViewController: UIViewController {
    private let designView = PDFDesignScreenView(screen: .signIn)
    private let youtubeButton = UIButton(type: .custom)
    private let tiktokButton = UIButton(type: .custom)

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

        youtubeButton.accessibilityLabel = "Continue with YouTube"
        youtubeButton.isAccessibilityElement = true
        youtubeButton.addTarget(self, action: #selector(youtubeTapped), for: .touchUpInside)
        designView.addSubview(youtubeButton)

        tiktokButton.accessibilityLabel = "Continue with TikTok"
        tiktokButton.isAccessibilityElement = true
        tiktokButton.addTarget(self, action: #selector(tiktokTapped), for: .touchUpInside)
        designView.addSubview(tiktokButton)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        designView.layoutIfNeeded()
        youtubeButton.frame = designView.frame(
            for: PDFDesign.youtubeButtonRect(isDark: isDark)
        )
        tiktokButton.frame = designView.frame(
            for: PDFDesign.tiktokButtonRect(isDark: isDark)
        )
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        view.setNeedsLayout()
    }

    private var isDark: Bool {
        return traitCollection.userInterfaceStyle == .dark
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
