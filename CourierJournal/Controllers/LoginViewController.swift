import UIKit

/// Экран входа. Переход на регистрацию — segue «showSignUp» в Storyboard.
final class LoginViewController: UIViewController {
    @IBOutlet private weak var emailField: PaddedTextField!
    @IBOutlet private weak var passwordField: PaddedTextField!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var faceIDButton: UIButton!

    private let auth = AppEnvironment.auth

    override func viewDidLoad() {
        super.viewDidLoad()
        emailField.delegate = self
        passwordField.delegate = self
        errorLabel.isHidden = true
        hideKeyboardOnTap()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        emailField.text = emailField.text?.isEmpty == false ? emailField.text : auth.lastUser?.email
        faceIDButton.isHidden = !canUseFaceID
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private var canUseFaceID: Bool {
        AppSettings.load().faceIDEnabled && auth.lastUser != nil && BiometricService.isAvailable
    }

    // MARK: - Actions

    @IBAction private func loginTapped(_ sender: UIButton) {
        login()
    }

    private func login() {
        view.endEditing(true)
        do {
            _ = try auth.signIn(email: emailField.text ?? "", password: passwordField.text ?? "")
            showError(nil)
            sceneDelegate?.showMain()
        } catch {
            showError(error.localizedDescription)
        }
    }

    @IBAction private func faceIDTapped(_ sender: UIButton) {
        guard let user = auth.lastUser else { return }
        BiometricService.authenticate(reason: "Войти в журнал курьера") { [weak self] success in
            guard success else { return }
            self?.auth.signInWithoutPassword(user)
            self?.sceneDelegate?.showMain()
        }
    }

    private func showError(_ message: String?) {
        errorLabel.text = message
        errorLabel.isHidden = message == nil
        passwordField.setError(message != nil)
    }
}

extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == emailField {
            passwordField.becomeFirstResponder()
        } else {
            login()
        }
        return true
    }
}
