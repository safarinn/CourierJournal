import UIKit

/// Экран магазина: данные из OpenStreetMap, итоги за месяц и история записей.
final class StoreDetailViewController: UIViewController {
    /// Передаётся из списка в prepare(for:sender:).
    var store: Store?

    @IBOutlet private weak var iconTile: UIView!
    @IBOutlet private weak var iconView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var typeLabel: UILabel!
    @IBOutlet private weak var addressLabel: UILabel!
    @IBOutlet private weak var hoursLabel: UILabel!
    @IBOutlet private weak var soldTitleLabel: UILabel!
    @IBOutlet private weak var soldLabel: UILabel!
    @IBOutlet private weak var replacedTitleLabel: UILabel!
    @IBOutlet private weak var replacedLabel: UILabel!
    @IBOutlet private weak var historyCountLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var mapButton: UIBarButtonItem!

    private let storage = AppEnvironment.storage()
    private var history: [Delivery] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        configureHeader()
        reloadHistory()
    }

    private func configureHeader() {
        guard let store else { return }
        nameLabel.text = store.name
        typeLabel.text = store.isCustom ? "\(store.type.title) · добавлен вами" : "\(store.type.title) · OpenStreetMap"
        addressLabel.text = store.street ?? "адрес не указан"
        let hours = store.openingHours ?? "часы не указаны"
        hoursLabel.text = store.phone.map { "\(hours) · \($0)" } ?? hours
        iconView.image = UIImage(systemName: store.type.iconName)
        iconTile.backgroundColor = store.type.tileColor
        iconView.tintColor = store.type.iconColor
        mapButton.isEnabled = store.latitude != nil
    }

    private func reloadHistory() {
        guard let store else { return }
        history = storage.deliveries()
            .filter { $0.storeId == store.id }
            .sorted { $0.date > $1.date }

        let calendar = Calendar.current
        let thisMonth = history.filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) }
        soldTitleLabel.text = "Продано за месяц"
        replacedTitleLabel.text = "Замена за месяц"
        soldLabel.text = thisMonth.totalSold.pieces
        replacedLabel.text = thisMonth.totalReplaced.pieces
        historyCountLabel.text = "\(history.count) зап."
        emptyLabel.isHidden = !history.isEmpty
        tableView.reloadData()
    }

    @IBAction private func mapTapped(_ sender: UIBarButtonItem) {
        guard let store, let lat = store.latitude, let lon = store.longitude else { return }
        let name = store.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "https://maps.apple.com/?ll=\(lat),\(lon)&q=\(name)") else { return }
        UIApplication.shared.open(url)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showEntry", let entry = segue.destination as? EntryViewController {
            entry.store = store
            entry.delegate = self
        }
    }
}

// MARK: - DeliveryFormDelegate (данные возвращаются с модального экрана)

extension StoreDetailViewController: DeliveryFormDelegate {
    func deliveryForm(_ controller: EntryViewController, didSave delivery: Delivery) {
        storage.add(delivery)
        reloadHistory()
    }
}

// MARK: - UITableViewDataSource

extension StoreDetailViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        history.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: DeliveryCell.identifier, for: indexPath)
        (cell as? DeliveryCell)?.configure(with: history[indexPath.row])
        return cell
    }
}
