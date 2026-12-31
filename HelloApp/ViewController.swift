import UIKit

final class ViewController: UIViewController {
    private let eclipsePlaque = DynamicIslandPlaqueView(frame: .zero)
    private let appNavigationController = UINavigationController()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        addChild(appNavigationController)
        appNavigationController.view.frame = view.bounds
        appNavigationController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(appNavigationController.view)
        appNavigationController.didMove(toParent: self)

        appNavigationController.setViewControllers([OnboardingViewController()], animated: false)
        appNavigationController.setNavigationBarHidden(true, animated: false)

        view.addSubview(eclipsePlaque)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        eclipsePlaque.layoutForCutout(in: view)
        view.bringSubviewToFront(eclipsePlaque)
    }
}
