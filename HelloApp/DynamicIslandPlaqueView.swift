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
/// The cutout composites above app content; the plaque and its contents are
/// aligned with the status-bar line and can be revealed in a screenshot.
final class DynamicIslandPlaqueView: UIView {
    private let imageView = UIImageView()
    private let label = UILabel()
    private let row = UIStackView()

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

        label.text = "Meow"
        label.textAlignment = .center
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false

        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 4
        row.translatesAutoresizingMaskIntoConstraints = false
        row.addArrangedSubview(imageView)
        row.addArrangedSubview(label)
        addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            row.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 20),
            imageView.heightAnchor.constraint(equalToConstant: 20)
        ])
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

        let width = min(
            CutoutDevice.plaqueWidth(screenWidth: screenWidth),
            screenWidth - 32
        )
        let height = isDynamicIsland
            ? min(32, topInset * 0.52)
            : min(24, topInset * 0.48)
        // Center the plaque on the status-bar line, not at the top edge.
        let statusBarCenter = topInset * 0.45
        let y = max(0, statusBarCenter - height / 2)

        frame = CGRect(
            x: (screenWidth - width) / 2,
            y: y,
            width: width,
            height: height
        )
        layer.cornerRadius = height / 2
        label.font = UIFont.systemFont(
            ofSize: max(12, min(18, height * 0.55)),
            weight: .bold
        )
        isHidden = false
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
