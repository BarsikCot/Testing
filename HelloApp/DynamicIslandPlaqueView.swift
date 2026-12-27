import UIKit
import Darwin

enum CutoutDevice {
    private static let identifier: String = {
        var size = 0
        guard sysctlbyname("hw.machine", nil, &size, nil, 0) == 0, size > 0 else {
            return "unknown"
        }
        var machine = [CChar](repeating: 0, count: size)
        guard sysctlbyname("hw.machine", &machine, &size, nil, 0) == 0 else {
            return "unknown"
        }
        return machine.withUnsafeBufferPointer { buffer in
            guard let baseAddress = buffer.baseAddress else { return "unknown" }
            return String(cString: baseAddress)
        }
    }()

    /// Compact plaque widths in points. Unknown/future models fall back to
    /// the actual screen width instead of relying on a fixed device list.
    static func plaqueWidth(screenWidth: CGFloat) -> CGFloat {
        switch identifier {
        case "iPhone14,4": // iPhone 13 mini
            return 96
        case "iPhone14,5", "iPhone14,2": // iPhone 13 / 13 Pro
            return 104
        case "iPhone14,3": // iPhone 13 Pro Max
            return 118
        case "iPhone15,2", "iPhone16,1": // iPhone 14 Pro / 15 Pro
            return 104
        case "iPhone15,3", "iPhone16,2": // iPhone 14 Pro Max / 15 Pro Max
            return 118
        default:
            if screenWidth >= 430 {
                return 132
            }
            if screenWidth >= 400 {
                return 118
            }
            return 104
        }
    }
}

/// A screenshot-visible plaque placed in the physical notch/Dynamic Island area.
/// Its center follows the real status-bar line, and its contents are centered
/// horizontally as one group.
final class DynamicIslandPlaqueView: UIView {
    private let imageView = UIImageView()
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
        backgroundColor = .white
        layer.masksToBounds = true
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        isHidden = true

        imageView.contentMode = .scaleAspectFit
        imageView.image = DynamicIslandPlaqueView.loadBoxerImage()
        imageView.isHidden = imageView.image == nil
        imageView.translatesAutoresizingMaskIntoConstraints = false

        label.text = "KissClient"
        label.textAlignment = .center
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false

        addSubview(imageView)
        addSubview(label)
    }

    func layoutForCutout(in container: UIView) {
        let topInset = container.safeAreaInsets.top
        let screenWidth = container.bounds.width
        let isDynamicIsland = topInset >= 55

        // Home-button devices use about 20 pt; notch models about 47 pt;
        // Dynamic Island models use 59+ pt.
        guard topInset >= 40, screenWidth > 0 else {
            isHidden = true
            return
        }

        if centerXConstraint == nil {
            let centerX = centerXAnchor.constraint(equalTo: container.centerXAnchor)
            let centerY = centerYAnchor.constraint(equalTo: container.topAnchor)
            let width = widthAnchor.constraint(equalToConstant: 100)
            let height = heightAnchor.constraint(equalToConstant: 20)
            centerXConstraint = centerX
            centerYConstraint = centerY
            widthConstraint = width
            heightConstraint = height
            NSLayoutConstraint.activate([centerX, centerY, width, height])
        }

        let scale: CGFloat = 0.9
        let width = min(
            CutoutDevice.plaqueWidth(screenWidth: screenWidth) * scale,
            screenWidth - 32
        )
        let height = (isDynamicIsland
            ? min(32, topInset * 0.52)
            : min(24, topInset * 0.48)) * scale

        // Use the actual status-bar frame when UIKit provides it. This keeps
        // the plaque on the same horizontal line as time/Wi-Fi/battery icons.
        let statusBarFrame = UIApplication.shared.statusBarFrame
        let statusBarCenter = statusBarFrame.height > 0
            ? statusBarFrame.midY
            : topInset * 0.5

        centerYConstraint?.constant = statusBarCenter
        widthConstraint?.constant = width
        heightConstraint?.constant = height
        layer.cornerRadius = height / 2
        label.font = UIFont.systemFont(
            ofSize: max(10, min(18, height * 0.52)),
            weight: .bold
        )
        isHidden = false
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let imageSide = min(20, bounds.height * 0.85)
        let spacing: CGFloat = 3
        let labelSize = label.intrinsicContentSize
        let imageWidth = imageView.isHidden ? 0 : imageSide + spacing
        let contentWidth = imageWidth + labelSize.width
        var x = max(0, (bounds.width - contentWidth) / 2)

        if !imageView.isHidden {
            imageView.frame = CGRect(
                x: x,
                y: (bounds.height - imageSide) / 2,
                width: imageSide,
                height: imageSide
            )
            x += imageSide + spacing
        }

        label.frame = CGRect(
            x: x,
            y: (bounds.height - labelSize.height) / 2,
            width: labelSize.width,
            height: labelSize.height
        )
    }

    private static func loadBoxerImage() -> UIImage? {
        if let image = UIImage(named: "boxer") {
            return image
        }
        if let url = Bundle.main.url(forResource: "boxer", withExtension: "png") {
            return UIImage(contentsOfFile: url.path)
        }
        if let url = Bundle.main.url(
            forResource: "boxer",
            withExtension: "png",
            subdirectory: "Assets"
        ) {
            return UIImage(contentsOfFile: url.path)
        }
        return nil
    }
}
