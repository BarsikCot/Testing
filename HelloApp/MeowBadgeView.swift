import UIKit

final class MeowBadgeView: UIView {
    private let imageView = UIImageView()
    private let fallbackLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.accessibilityLabel = "Meow"

        fallbackLabel.text = "Meow"
        fallbackLabel.textAlignment = .center
        fallbackLabel.font = UIFont.systemFont(ofSize: 38, weight: .bold)
        fallbackLabel.textColor = .black
        fallbackLabel.translatesAutoresizingMaskIntoConstraints = false

        addSubview(imageView)
        addSubview(fallbackLabel)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            fallbackLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            fallbackLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        if let image = MeowBadgeView.loadBadgeImage() {
            imageView.image = image
            fallbackLabel.isHidden = true
        } else {
            // Fallback keeps the UI useful even if resources are not copied.
            backgroundColor = .white
            layer.cornerRadius = 28
            layer.shadowColor = UIColor.black.cgColor
            layer.shadowOpacity = 0.12
            layer.shadowRadius = 12
            layer.shadowOffset = CGSize(width: 0, height: 6)
            imageView.isHidden = true
            fallbackLabel.isHidden = false
        }
    }

    private static func loadBadgeImage() -> UIImage? {
        if let image = UIImage(named: "meow_badge") {
            return image
        }
        if let url = Bundle.main.url(forResource: "meow_badge", withExtension: "png") {
            return UIImage(contentsOfFile: url.path)
        }
        if let url = Bundle.main.url(
            forResource: "meow_badge",
            withExtension: "png",
            subdirectory: "Assets"
        ) {
            return UIImage(contentsOfFile: url.path)
        }
        return nil
    }
}
