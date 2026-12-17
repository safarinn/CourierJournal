import UIKit

/// Вкладка «Магазины»: список магазинов из Overpass API + свои магазины курьера.
final class StoresViewController: UIViewController {
    @IBOutlet private weak var dateLabel: UILabel!
    @IBOutlet private weak var profitLabel: UILabel!
    @IBOutlet private weak var soldLabel: UILabel!
    @IBOutlet private weak var replacedLabel: UILabel!
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var filterControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var loadingView: UIView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var errorView: UIView!
    @IBOutlet private weak var errorMessageLabel: UILabel!
    @IBOutlet private weak var offlineBanner: UIView!

    private let service = AppEnvironment.storeService
    private var storage = AppEnvironment.storage()

    private var apiStores: [Store] = []
    private var visibleStores: [Store] = []
    private var soldToday: [String: Int] = [:]

    private var state: LoadState = .loading {
        didSet { render() }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        searchBar.delegate = self
        loadStores()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        storage = AppEnvironment.storage()
        if let selected = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selected, animated: animated)
        }
        refreshToday()
        applyFilter()
    }

    // MARK: - Loading

    private func loadStores() {
        state = .loading
        Task {
            do {
                let stores = try await service.fetchStores()
                await MainActor.run {
                    self.apiStores = stores
                    self.applyFilter()
                    self.state = .loaded
                }
            } catch {
                await MainActor.run {
                    self.showNetworkError(error.localizedDescription)
                }
            }
        }
    }

    /// Без сети курьер всё равно должен вести записи: если есть свои магазины,
    /// показываем их с плашкой «нет связи», а полный экран ошибки — только когда показать нечего.
    private func showNetworkError(_ message: String) {
        state = storage.customStores().isEmpty ? .failed(message: message) : .offline(message: message)
    }

    private func render() {
        offlineBanner.isHidden = true
        switch state {
        case .loading:
            loadingView.isHidden = false
            spinner.startAnimating()
            errorView.isHidden = true
            tableView.isHidden = true
        case .loaded, .offline:
            loadingView.isHidden = true
            spinner.stopAnimating()
            errorView.isHidden = true
            tableView.isHidden = false
            offlineBanner.isHidden = state == .loaded
            tableView.reloadData()
        case .failed(let message):
            loadingView.isHidden = true
            spinner.stopAnimating()
            errorView.isHidden = false
            tableView.isHidden = true
            errorMessageLabel.text = message + "\nВаши записи сохранены на телефоне."
        }
    }

    /// Сводка за сегодня в тёмной карточке и «шт сегодня» у каждого магазина.
    private func refreshToday() {
        let settings = AppSettings.load()
        let today = storage.deliveries().filter { Calendar.current.isDateInToday($0.date) }

        soldToday = Dictionary(grouping: today, by: { $0.storeId })
            .mapValues { $0.totalSold }

        dateLabel.text = DateText.header(Date())
        profitLabel.text = today.totalProfit(using: settings).tenge
        soldLabel.text = today.totalSold.pieces
        replacedLabel.text = today.totalReplaced.pieces
    }

    private func applyFilter() {
        var stores = storage.customStores() + apiStores

        switch filterControl.selectedSegmentIndex {
        case 1: stores = stores.filter { $0.type == .supermarket }
        case 2: stores = stores.filter { $0.type == .convenience }
        default: break
        }

        let query = (searchBar.text ?? "").trimmingCharacters(in: .whitespaces)
        if !query.isEmpty {
            stores = stores.filter {
                $0.name.localizedCaseInsensitiveContains(query)
                    || ($0.street ?? "").localizedCaseInsensitiveContains(query)
            }
        }

        // Сначала магазины, где сегодня уже были.
        visibleStores = stores.sorted { (soldToday[$0.id] ?? 0) > (soldToday[$1.id] ?? 0) }
        tableView.reloadData()
    }

    // MARK: - Actions

    @IBAction private func filterChanged(_ sender: UISegmentedControl) {
        applyFilter()
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadStores()
    }

    /// Без сети можно работать со своими магазинами и смотреть отчёт.
    @IBAction private func openReportTapped(_ sender: UIButton) {
        tabBarController?.selectedIndex = 1
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showStore",
           let detail = segue.destination as? StoreDetailViewController,
           let indexPath = tableView.indexPathForSelectedRow {
            detail.store = visibleStores[indexPath.row]
        }

        if segue.identifier == "showAddStore",
           let addStore = segue.destination as? AddStoreViewController {
            // Новый магазин возвращается сюда через замыкание.
            addStore.onSave = { [weak self] store in
                self?.storage.add(store)
                self?.applyFilter()
                // Был экран ошибки — теперь есть что показать; во время загрузки ждём API.
                if case .failed(let message) = self?.state { self?.state = .offline(message: message) }
            }
        }
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate

extension StoresViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleStores.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: StoreCell.identifier, for: indexPath)
        if let storeCell = cell as? StoreCell {
            let store = visibleStores[indexPath.row]
            storeCell.configure(with: store, soldToday: soldToday[store.id] ?? 0)
        }
        return cell
    }
}

// MARK: - UISearchBarDelegate

extension StoresViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        applyFilter()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
