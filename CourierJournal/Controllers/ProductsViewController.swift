import UIKit

/// Список товаров курьера (открывается из настроек).
/// «+» открывает форму нового товара, нажатие на товар — ту же форму для изменения.
final class ProductsViewController: UIViewController {
    @IBOutlet private weak var tableView: UITableView!

    private let storage = AppEnvironment.storage()
    private var products: [Product] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        reload()
    }

    private func reload() {
        products = storage.products()
        tableView.reloadData()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard let form = segue.destination as? ProductFormViewController else { return }

        if segue.identifier == "editProduct", let indexPath = tableView.indexPathForSelectedRow {
            form.product = products[indexPath.row]
            tableView.deselectRow(at: indexPath, animated: true)
        }

        // Форма возвращает товар через замыкание — и новый, и изменённый.
        form.onSave = { [weak self] product in
            self?.storage.save(product)
            self?.reload()
        }
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate

extension ProductsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        products.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ProductCell.identifier, for: indexPath)
        (cell as? ProductCell)?.configure(with: products[indexPath.row])
        return cell
    }

    /// Свайп влево удаляет товар. Последний товар удалить нельзя.
    /// Старые записи не пострадают: в них сохранены название и цена.
    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard products.count > 1 else { return nil }
        let product = products[indexPath.row]
        let delete = UIContextualAction(style: .destructive, title: "Удалить") { [weak self] _, _, done in
            self?.storage.deleteProduct(id: product.id)
            self?.reload()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
