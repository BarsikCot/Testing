import UIKit

/// A lightweight Liquid Glass–style container that also works on iOS 14.
final class LiquidGlassView: UIView {
    private let blurView: UIVisualEffectView
    let contentView: UIView

    override init(frame: CGRect) {
        blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
        contentView = UIView()
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        blurView = UIVisualEffectView(effect: nil)
        contentView = UIView()
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        layer.cornerRadius = 24
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.55).cgColor
        clipsToBounds = true

        blurView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.backgroundColor = .white.withAlphaComponent(0.12)

        addSubview(blurView)
        addSubview(contentView)

        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentView.topAnchor.constraint(equalTo: topAnchor),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func setGlassEnabled(_ enabled: Bool) {
        if enabled {
            blurView.effect = UIBlurEffect(style: .systemMaterial)
            contentView.backgroundColor = .white.withAlphaComponent(0.12)
            layer.borderColor = UIColor.white.withAlphaComponent(0.55).cgColor
        } else {
            blurView.effect = nil
            contentView.backgroundColor = .secondarySystemBackground
            layer.borderColor = UIColor.separator.cgColor
        }
    }
}
