import UIKit

/// Вкладка «Настройки»: аккаунт, товары с ценами, переключатели.
final class SettingsViewController: UIViewController {
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var emailLabel: UILabel!
    @IBOutlet private weak var productsLabel: UILabel!
    @IBOutlet private weak var subtractSwitch: UISwitch!
    @IBOutlet private weak var faceIDSwitch: UISwitch!
    @IBOutlet private weak var hintLabel: UILabel!

    private var settings = AppSettings.load()

    override func viewDidLoad() {
        super.viewDidLoad()
        faceIDSwitch.isEnabled = BiometricService.isAvailable
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        settings = AppSettings.load()
        let user = AppEnvironment.auth.currentUser
        nameLabel.text = user?.name ?? "Гость"
        emailLabel.text = user?.email
        productsLabel.text = productsSummary()
        subtractSwitch.isOn = settings.subtractReplacement
        faceIDSwitch.isOn = settings.faceIDEnabled
        render()
    }

    /// «Французский хот-дог и ещё 2»
    private func productsSummary() -> String {
        let products = AppEnvironment.storage().products()
        guard let first = products.first else { return "" }
        return products.count > 1 ? "\(first.name) и ещё \(products.count - 1)" : first.name
    }

    private func render() {
        hintLabel.text = settings.subtractReplacement
            ? "Каждая замена уменьшает прибыль на себестоимость: свежие штуки вы отдаёте бесплатно."
            : "Замена считается только в штуках и не влияет на прибыль."
    }

    // MARK: - Actions

    @IBAction private func switchChanged(_ sender: UISwitch) {
        settings.subtractReplacement = subtractSwitch.isOn
        settings.faceIDEnabled = faceIDSwitch.isOn
        settings.save()
        render()
    }

    @IBAction private func logoutTapped(_ sender: UIButton) {
        let alert = UIAlertController(
            title: "Выйти из аккаунта?",
            message: "Записи останутся на телефоне.",
            preferredStyle: .actionSheet
        )
        alert.addAction(UIAlertAction(title: "Выйти", style: .destructive) { [weak self] _ in
            AppEnvironment.auth.signOut()
            self?.sceneDelegate?.showAuth()
        })
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
}
