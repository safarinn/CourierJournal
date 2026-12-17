import UIKit

/// Модальный экран «Новый магазин» — если магазина нет в OpenStreetMap.
/// Готовый магазин возвращается в список через замыкание `onSave`.
final class AddStoreViewController: UIViewController {
    // MARK: - Properties

    var onSave: ((Store) -> Void)?

    // MARK: - Outlets

    @IBOutlet private weak var nameField: PaddedTextField!
    @IBOutlet private weak var typeControl: UISegmentedControl!
    @IBOutlet private weak var streetField: PaddedTextField!
    @IBOutlet private weak var hoursField: PaddedTextField!
    @IBOutlet private weak var phoneField: PaddedTextField!
    @IBOutlet private weak var errorLabel: UILabel!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        errorLabel.isHidden = true
        [nameField, streetField, hoursField, phoneField].forEach { $0?.delegate = self }
        hideKeyboardOnTap()
    }

    // MARK: - Actions

    @IBAction private func closeTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
        let name = clean(nameField.text)
        guard let name else {
            errorLabel.text = "Введите название магазина."
            errorLabel.isHidden = false
            nameField.setError(true)
            return
        }

        let store = Store(
            id: "custom-\(UUID().uuidString)",
            name: name,
            type: typeControl.selectedSegmentIndex == 0 ? .supermarket : .convenience,
            street: clean(streetField.text),
            openingHours: clean(hoursField.text),
            phone: clean(phoneField.text),
            latitude: nil,
            longitude: nil,
            isCustom: true
        )
        onSave?(store)
        dismiss(animated: true)
    }

    // MARK: - Helpers

    /// Пустую строку превращаем в nil — как у магазинов из API без этих данных.
    private func clean(_ text: String?) -> String? {
        let value = (text ?? "").trimmingCharacters(in: .whitespaces)
        return value.isEmpty ? nil : value
    }
}

// MARK: - UITextFieldDelegate

extension AddStoreViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nameField: streetField.becomeFirstResponder()
        case streetField: hoursField.becomeFirstResponder()
        case hoursField: phoneField.becomeFirstResponder()
        default: textField.resignFirstResponder()
        }
        return true
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        (textField as? PaddedTextField)?.setError(false)
        errorLabel.isHidden = true
    }
}
