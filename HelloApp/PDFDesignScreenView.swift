import UIKit
import PDFKit

/// Displays a vector screen from the supplied PDF and masks its original
/// plaque so the status-bar plaque can be positioned independently.
final class PDFDesignScreenView: UIView {
    private let screen: PDFDesignScreen
    private var lightPDFView: PDFView?
    private var darkPDFView: PDFView?
    private let plaqueCoverView = UIView()
    private var displayFrame = CGRect.zero
    private var displayScale: CGFloat = 1

    init(screen: PDFDesignScreen) {
        self.screen = screen
        super.init(frame: .zero)
        backgroundColor = .systemBackground
        clipsToBounds = true

        lightPDFView = PDFDesign.makePDFView(
            sourceRect: PDFDesign.screenRect(for: screen, isDark: false)
        )
        darkPDFView = PDFDesign.makePDFView(
            sourceRect: PDFDesign.screenRect(for: screen, isDark: true)
        )

        if let lightPDFView = lightPDFView {
            addSubview(lightPDFView)
        }
        if let darkPDFView = darkPDFView {
            addSubview(darkPDFView)
        }

        plaqueCoverView.isUserInteractionEnabled = false
        addSubview(plaqueCoverView)
        updateAppearance()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private var isDark: Bool {
        return traitCollection.userInterfaceStyle == .dark
    }

    private var activePDFView: PDFView? {
        return isDark ? darkPDFView : lightPDFView
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateAppearance()
        setNeedsLayout()
    }

    private func updateAppearance() {
        lightPDFView?.isHidden = isDark
        darkPDFView?.isHidden = !isDark
        plaqueCoverView.backgroundColor = isDark ? .black : .white
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let pdfView = activePDFView else {
            plaqueCoverView.isHidden = true
            return
        }

        plaqueCoverView.isHidden = false
        let sourceRect = PDFDesign.screenRect(for: screen, isDark: isDark)
        let scale = min(bounds.width / sourceRect.width, bounds.height / sourceRect.height)
        guard scale > 0 else {
            return
        }

        let displaySize = CGSize(
            width: sourceRect.width * scale,
            height: sourceRect.height * scale
        )
        displayScale = scale
        displayFrame = CGRect(
            x: (bounds.width - displaySize.width) / 2,
            y: (bounds.height - displaySize.height) / 2,
            width: displaySize.width,
            height: displaySize.height
        )

        pdfView.frame = displayFrame
        if abs(pdfView.scaleFactor - scale) > 0.001 {
            pdfView.scaleFactor = scale
        }

        let plaqueRect = PDFDesign.plaqueRect(for: screen, isDark: isDark)
        // Include the small offset shadow present on the dark onboarding
        // artwork while leaving the surrounding screen unchanged.
        plaqueCoverView.frame = frame(for: plaqueRect).insetBy(dx: -2, dy: -4)
    }

    /// Converts a rectangle in the PDF's top-left coordinates to this view's
    /// coordinates. Transparent controls use the same mapping as the artwork.
    func frame(for sourceRect: CGRect) -> CGRect {
        let screenRect = PDFDesign.screenRect(for: screen, isDark: isDark)
        return CGRect(
            x: displayFrame.minX + (sourceRect.minX - screenRect.minX) * displayScale,
            y: displayFrame.minY + (sourceRect.minY - screenRect.minY) * displayScale,
            width: sourceRect.width * displayScale,
            height: sourceRect.height * displayScale
        )
    }
}
