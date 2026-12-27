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
/// The system cutout composites above app content, so the plaque is physically
/// covered on-device; a screenshot can reveal it when the cutout is not captured.
final class DynamicIslandPlaqueView: UIView {
    private let label = UILabel()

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

        label.text = "Meow"
        label.textAlignment = .center
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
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
        let y = isDynamicIsland
            ? max(4, (topInset - height) / 2 - 4)
            : 2

        frame = CGRect(
            x: (screenWidth - width) / 2,
            y: y,
            width: width,
            height: height
        )
        layer.cornerRadius = height / 2
        label.font = UIFont.systemFont(
            ofSize: max(12, min(18, height * 0.52)),
            weight: .bold
        )
        isHidden = false
    }
}
