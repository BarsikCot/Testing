import UIKit

final class ViewController: UIViewController {
    private let dynamicIslandPlaque = DynamicIslandPlaqueView()
    private let appNavigationController = UINavigationController()
    private var showingChats = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        addChild(appNavigationController)
        appNavigationController.view.frame = view.bounds
        appNavigationController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(appNavigationController.view)
        appNavigationController.didMove(toParent: self)

        view.addSubview(dynamicIslandPlaque)
        TelegramService.shared.start()
        updateRootViewController()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(authorizationDidChange),
            name: .telegramAuthorizationDidChange,
            object: nil
        )
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        dynamicIslandPlaque.layoutForCutout(in: view)
        view.bringSubviewToFront(dynamicIslandPlaque)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func authorizationDidChange() {
        updateRootViewController()
    }

    private func updateRootViewController() {
        let isReady = TelegramService.shared.authorizationState == .ready
        guard isReady != showingChats || appNavigationController.viewControllers.isEmpty else {
            return
        }

        showingChats = isReady
        let rootViewController: UIViewController = isReady
            ? TelegramChatsViewController()
            : TelegramLoginViewController()
        appNavigationController.setViewControllers([rootViewController], animated: false)
        appNavigationController.setNavigationBarHidden(!isReady, animated: false)
    }
}
