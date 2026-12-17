import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        // Окно создаётся из Main.storyboard (стартовый экран — вход).
        // Если пользователь уже вошёл, сразу показываем вкладки.
        if AppEnvironment.auth.currentUser != nil {
            showMain(animated: false)
        }
    }

    /// Переключает корневой экран: вкладки после входа.
    func showMain(animated: Bool = true) {
        setRoot(identifier: "MainTab", animated: animated)
    }

    /// Переключает корневой экран: вход после выхода из аккаунта.
    func showAuth() {
        setRoot(identifier: "AuthNav", animated: true)
    }

    private func setRoot(identifier: String, animated: Bool) {
        guard let window else { return }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let controller = storyboard.instantiateViewController(withIdentifier: identifier)
        window.rootViewController = controller
        if animated {
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
        }
    }
}

extension UIViewController {
    /// SceneDelegate текущего окна — чтобы сменить корневой экран после входа/выхода.
    var sceneDelegate: SceneDelegate? {
        view.window?.windowScene?.delegate as? SceneDelegate
    }

    /// Прячет клавиатуру по тапу в пустое место.
    func hideKeyboardOnTap() {
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
