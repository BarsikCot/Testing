import UIKit
import Darwin

enum DynamicIslandDevice {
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

    /// Compact Dynamic Island widths in points. Unknown/future models fall back
    /// to the actual screen width instead of relying on a fixed device list.
    static func plaqueWidth(screenWidth: CGFloat) -> CGFloat {
        switch identifier {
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

/// A screenshot-visible plaque placed in the physical Dynamic Island area.
/// The system island composites above app content, so the plaque is physically
/// covered on-device; an inactive-island screenshot can reveal it instead.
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

    func layoutForDynamicIsland(in container: UIView) {
        let topInset = container.safeAreaInsets.top
        let screenWidth = container.bounds.width

        // Notch models use roughly 44–48 pt; Dynamic Island models use 59+ pt.
        guard topInset >= 55, screenWidth > 0 else {
            isHidden = true
            return
        }

        let width = min(
            DynamicIslandDevice.plaqueWidth(screenWidth: screenWidth),
            screenWidth - 32
        )
        let height = min(32, topInset * 0.52)
        let y = max(4, (topInset - height) / 2 - 4)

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
