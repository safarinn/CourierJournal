import UIKit

final class SignUpViewController: UIViewController {
    // MARK: - Outlets

    @IBOutlet private weak var nameField: PaddedTextField!
    @IBOutlet private weak var emailField: PaddedTextField!
    @IBOutlet private weak var passwordField: PaddedTextField!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var faceIDSwitch: UISwitch!

    // MARK: - Properties

    private let auth = AppEnvironment.auth

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        errorLabel.isHidden = true
        faceIDSwitch.isOn = BiometricService.isAvailable
        [nameField, emailField, passwordField].forEach { $0?.delegate = self }
        hideKeyboardOnTap()
    }

    // MARK: - Actions

    @IBAction private func createTapped(_ sender: UIButton) {
        view.endEditing(true)
        do {
            _ = try auth.signUp(
                name: nameField.text ?? "",
                email: emailField.text ?? "",
                password: passwordField.text ?? ""
            )
            var settings = AppSettings.load()
            settings.faceIDEnabled = faceIDSwitch.isOn
            settings.save()
            sceneDelegate?.showMain()
        } catch {
            errorLabel.text = error.localizedDescription
            errorLabel.isHidden = false
            passwordField.setError((error as? AuthError) == .shortPassword)
        }
    }
}

// MARK: - UITextFieldDelegate

extension SignUpViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nameField: emailField.becomeFirstResponder()
        case emailField: passwordField.becomeFirstResponder()
        default: textField.resignFirstResponder()
        }
        return true
    }
}
