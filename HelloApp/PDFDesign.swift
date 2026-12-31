import UIKit
import PDFKit

enum PDFDesignScreen {
    case onboarding
    case signIn
}

/// PDFView's default implementation paints the page white first. The supplied
/// artwork already contains its own light/dark background, so preserve its
/// original pixels and transparency instead.
private final class DesignPDFView: PDFView {
    override func draw(_ page: PDFPage, to context: CGContext) {
        page.draw(with: displayBox, to: context)
    }
}

/// Coordinates below use the PDF's top-left coordinate system, as in the
/// supplied design. PDFKit receives the converted bottom-left rectangles.
enum PDFDesign {
    static let designSize = CGSize(width: 402, height: 874)
    static let plaqueSize = CGSize(width: 110, height: 27)

    static func screenRect(for screen: PDFDesignScreen, isDark: Bool) -> CGRect {
        let x: CGFloat
        switch screen {
        case .onboarding:
            x = 0
        case .signIn:
            x = 515
        }
        return CGRect(x: x, y: isDark ? 1005 : 0, width: 402, height: 874)
    }

    static func plaqueRect(for screen: PDFDesignScreen, isDark: Bool) -> CGRect {
        switch (screen, isDark) {
        case (.onboarding, false):
            return CGRect(x: 146, y: 19, width: 110, height: 27)
        case (.signIn, false):
            return CGRect(x: 658, y: 20, width: 110, height: 27)
        case (.onboarding, true):
            return CGRect(x: 146, y: 1021, width: 110, height: 27)
        case (.signIn, true):
            return CGRect(x: 658, y: 1025, width: 110, height: 27)
        }
    }

    static func continueButtonRect(isDark: Bool) -> CGRect {
        return isDark
            ? CGRect(x: 62, y: 1770, width: 290, height: 66)
            : CGRect(x: 56, y: 772, width: 290, height: 66)
    }

    static func youtubeButtonRect(isDark: Bool) -> CGRect {
        return isDark
            ? CGRect(x: 591, y: 1396, width: 249, height: 38)
            : CGRect(x: 591, y: 391, width: 249, height: 38)
    }

    static func tiktokButtonRect(isDark: Bool) -> CGRect {
        return isDark
            ? CGRect(x: 591, y: 1449, width: 249, height: 38)
            : CGRect(x: 591, y: 444, width: 249, height: 38)
    }

    /// Creates a PDFView showing only the requested vector region. No raster
    /// assets or replacement fonts are generated.
    static func makePDFView(sourceRect: CGRect) -> PDFView? {
        guard let url = Bundle.main.url(forResource: "Design", withExtension: "pdf")
                ?? Bundle.main.url(forResource: "Design", withExtension: "pdf", subdirectory: "Assets"),
              let document = PDFDocument(url: url),
              let page = document.page(at: 0) else {
            return nil
        }

        let mediaBox = page.bounds(for: .mediaBox)
        let cropRect = CGRect(
            x: mediaBox.minX + sourceRect.minX,
            y: mediaBox.maxY - sourceRect.maxY,
            width: sourceRect.width,
            height: sourceRect.height
        )
        page.displaysAnnotations = false
        page.setBounds(cropRect, for: .cropBox)

        let view = DesignPDFView()
        view.document = document
        view.displayBox = .cropBox
        view.displayMode = .singlePage
        view.displayDirection = .vertical
        view.displaysPageBreaks = false
        view.pageBreakMargins = .zero
        view.pageShadowsEnabled = false
        view.autoScales = false
        view.minScaleFactor = 0.01
        view.maxScaleFactor = 10
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        view.goToFirstPage(nil)
        return view
    }
}
