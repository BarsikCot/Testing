import UIKit
import PDFKit

/// The plaque artwork is a vector crop of the supplied PDF. Its scale follows
/// the design and its center follows the actual status-bar line.
final class DynamicIslandPlaqueView: UIView {
    private var lightPDFView: PDFView?
    private var darkPDFView: PDFView?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        clipsToBounds = true
        layer.masksToBounds = true
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        isHidden = true

        lightPDFView = PDFDesign.makePDFView(
            sourceRect: PDFDesign.plaqueRect(for: .onboarding, isDark: false)
        )
        darkPDFView = PDFDesign.makePDFView(
            sourceRect: PDFDesign.plaqueRect(for: .onboarding, isDark: true)
        )

        if let lightPDFView = lightPDFView {
            addSubview(lightPDFView)
        }
        if let darkPDFView = darkPDFView {
            addSubview(darkPDFView)
        }
        updateAppearance()
    }

    private var isDark: Bool {
        return traitCollection.userInterfaceStyle == .dark
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateAppearance()
        setNeedsLayout()
    }

    private func updateAppearance() {
        lightPDFView?.isHidden = isDark
        darkPDFView?.isHidden = !isDark
    }

    func layoutForCutout(in container: UIView) {
        let topInset = container.safeAreaInsets.top
        let screenSize = container.bounds.size
        guard topInset >= 40, screenSize.width > 0, screenSize.height > 0 else {
            isHidden = true
            return
        }

        // Use the same uniform scale as the PDF screen, without arbitrary
        // device-specific widths or a separate resized artwork asset.
        let designScale = min(
            screenSize.width / PDFDesign.designSize.width,
            screenSize.height / PDFDesign.designSize.height
        )
        let width = PDFDesign.plaqueSize.width * designScale
        let height = PDFDesign.plaqueSize.height * designScale

        // This is the same status-bar line as time/Wi-Fi/battery in the
        // original project, rather than an estimated safe-area position.
        let statusBarFrame = container.window?.windowScene?.statusBarManager?.statusBarFrame
            ?? UIApplication.shared.statusBarFrame
        let statusBarCenter = statusBarFrame.height > 0
            ? statusBarFrame.midY
            : topInset * 0.5

        frame = CGRect(
            x: container.bounds.midX - width / 2,
            y: statusBarCenter - height / 2,
            width: width,
            height: height
        )
        layer.cornerRadius = height / 2
        isHidden = false
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.height > 0 else {
            return
        }

        // Preserve the PDF plaque's aspect ratio inside its bounding box.
        let sourceSize = PDFDesign.plaqueSize
        let scale = min(bounds.width / sourceSize.width, bounds.height / sourceSize.height)
        let size = CGSize(width: sourceSize.width * scale, height: sourceSize.height * scale)
        let pdfFrame = CGRect(
            x: (bounds.width - size.width) / 2,
            y: (bounds.height - size.height) / 2,
            width: size.width,
            height: size.height
        )

        for pdfView in [lightPDFView, darkPDFView] {
            guard let pdfView = pdfView else { continue }
            pdfView.frame = pdfFrame
            if abs(pdfView.scaleFactor - scale) > 0.001 {
                pdfView.scaleFactor = scale
            }
        }
        updateAppearance()
    }
}
