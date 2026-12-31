import UIKit

/// Theme-aware Eclipse plaque positioned on the physical cutout/status-bar line.
final class DynamicIslandPlaqueView: UIView {
    private let markImageView = UIImageView()
    private let label = UILabel()

    private var centerXConstraint: NSLayoutConstraint?
    private var centerYConstraint: NSLayoutConstraint?
    private var widthConstraint: NSLayoutConstraint?
    private var heightConstraint: NSLayoutConstraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false
        layer.masksToBounds = true
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        isHidden = true

        markImageView.contentMode = .scaleAspectFit
        markImageView.image = UIImage(systemName: "record.circle")?.withRenderingMode(.alwaysTemplate)
        markImageView.isHidden = markImageView.image == nil
        markImageView.translatesAutoresizingMaskIntoConstraints = false

        label.text = "Eclipse"
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.8
        label.translatesAutoresizingMaskIntoConstraints = false

        addSubview(markImageView)
        addSubview(label)
        updateAppearance()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateAppearance()
    }

    private func updateAppearance() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        backgroundColor = isDark ? .white : .black
        let foreground: UIColor = isDark ? .black : .white
        label.textColor = foreground
        markImageView.tintColor = foreground
    }

    func layoutForCutout(in container: UIView) {
        let topInset = container.safeAreaInsets.top
        let screenWidth = container.bounds.width

        guard topInset >= 40, screenWidth >= 142 else {
            isHidden = true
            return
        }

        if centerXConstraint == nil {
            let centerX = centerXAnchor.constraint(equalTo: container.centerXAnchor)
            let centerY = centerYAnchor.constraint(equalTo: container.topAnchor)
            let width = widthAnchor.constraint(equalToConstant: 110)
            let height = heightAnchor.constraint(equalToConstant: 27)
            centerXConstraint = centerX
            centerYConstraint = centerY
            widthConstraint = width
            heightConstraint = height
            NSLayoutConstraint.activate([centerX, centerY, width, height])
        }

        let isDynamicIsland = topInset >= 55
        let verticalRatio: CGFloat = isDynamicIsland ? 0.55 : 0.70
        centerYConstraint?.constant = topInset * verticalRatio
        widthConstraint?.constant = min(110, screenWidth - 32)
        heightConstraint?.constant = 27
        layer.cornerRadius = 13.5
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        updateAppearance()
        isHidden = false
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let imageSide = max(0, min(25, bounds.height - 2))
        let imageX: CGFloat = 1
        if !markImageView.isHidden {
            markImageView.frame = CGRect(
                x: imageX,
                y: (bounds.height - imageSide) / 2,
                width: imageSide,
                height: imageSide
            )
        }

        let labelX: CGFloat = markImageView.isHidden ? 16 : 36
        let labelSize = label.intrinsicContentSize
        label.frame = CGRect(
            x: labelX,
            y: (bounds.height - labelSize.height) / 2,
            width: max(0, bounds.width - labelX - 20),
            height: labelSize.height
        )
    }
}
