import UIKit
import SpriteKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = GameViewController()
        window?.makeKeyAndVisible()
        return true
    }
}

final class GameViewController: UIViewController {
    override func loadView() { view = SKView() }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let sk = view as? SKView, sk.scene == nil, sk.bounds.width > 0 else { return }
        let scene = GameScene(size: sk.bounds.size)
        scene.scaleMode = .resizeFill
        sk.presentScene(scene)
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
}
