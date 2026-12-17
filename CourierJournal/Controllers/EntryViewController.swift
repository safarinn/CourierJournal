import UIKit

/// Через этот протокол модальный экран возвращает новую запись экрану магазина.
protocol DeliveryFormDelegate: AnyObject {
    func deliveryForm(_ controller: EntryViewController, didSave delivery: Delivery)
}

/// Модальный экран «Новая запись»: товар, продано / замена и живой расчёт прибыли.
final class EntryViewController: UIViewController {
    var store: Store?
    weak var delegate: DeliveryFormDelegate?

    @IBOutlet private weak var storeLabel: UILabel!
    @IBOutlet private weak var productButton: UIButton!
    @IBOutlet private weak var datePicker: UIDatePicker!
    @IBOutlet private weak var soldValueLabel: UILabel!
    @IBOutlet private weak var soldStepper: UIStepper!
    @IBOutlet private weak var replacedValueLabel: UILabel!
    @IBOutlet private weak var replacedStepper: UIStepper!
    @IBOutlet private weak var profitLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var revenueLabel: UILabel!
    @IBOutlet private weak var costLabel: UILabel!
    @IBOutlet private weak var replacementCostLabel: UILabel!
    @IBOutlet private weak var saveButton: UIButton!

    private let settings = AppSettings.load()
    private let products = AppEnvironment.storage().products()
    private var selectedProduct: Product?

    override func viewDidLoad() {
        super.viewDidLoad()
        storeLabel.text = [store?.name, store?.street].compactMap { $0 }.joined(separator: " · ")
        datePicker.maximumDate = Date()
        selectedProduct = products.first
        updateProductMenu()
        updateTotals()
    }

    /// Выпадающее меню со списком товаров (UIMenu у кнопки).
    private func updateProductMenu() {
        let actions = products.map { product in
            UIAction(
                title: product.name,
                subtitle: product.priceText,
                state: product.id == selectedProduct?.id ? .on : .off
            ) { [weak self] _ in
                self?.selectedProduct = product
                self?.updateProductMenu()
                self?.updateTotals()
            }
        }
        productButton.menu = UIMenu(title: "Что продали", children: actions)
        productButton.showsMenuAsPrimaryAction = true

        // Название товара и маленькая стрелка справа — видно, что это выбор из списка.
        var config = UIButton.Configuration.plain()
        var title = AttributedString(selectedProduct?.name ?? "Выберите товар")
        title.font = .systemFont(ofSize: 15, weight: .bold)
        title.foregroundColor = Theme.ink
        config.attributedTitle = title
        config.image = UIImage(systemName: "chevron.up.chevron.down")
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
        config.imagePlacement = .trailing
        config.imagePadding = 6
        config.baseForegroundColor = Theme.accent
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        productButton.configuration = config
    }

    private var sold: Int { Int(soldStepper.value) }
    private var replaced: Int { Int(replacedStepper.value) }

    private func updateTotals() {
        soldValueLabel.text = "\(sold)"
        replacedValueLabel.text = "\(replaced)"

        let draft = makeDelivery()
        let cost = draft.cost ?? settings.cost
        priceLabel.text = "\((draft.price ?? settings.price).tenge) / \(cost.tenge)\nцена / себест."
        profitLabel.text = draft.profit(using: settings).tenge
        revenueLabel.text = draft.revenue(using: settings).tenge
        costLabel.text = (-sold * cost).tenge
        replacementCostLabel.text = settings.subtractReplacement ? (-replaced * cost).tenge : "не учитывается"

        saveButton.isEnabled = sold > 0 || replaced > 0
        saveButton.alpha = saveButton.isEnabled ? 1 : 0.5
    }

    private func makeDelivery() -> Delivery {
        Delivery(
            storeId: store?.id ?? "",
            storeName: store?.name ?? "",
            date: datePicker.date,
            sold: sold,
            replaced: replaced,
            product: selectedProduct
        )
    }

    // MARK: - Actions

    @IBAction private func stepperChanged(_ sender: UIStepper) {
        updateTotals()
    }

    @IBAction private func closeTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
        delegate?.deliveryForm(self, didSave: makeDelivery())
        dismiss(animated: true)
    }
}
