import UIKit
import DGCharts

/// Вкладка «Отчёт»: продажи, замена и прибыль за день / неделю / месяц / свой период.
final class ReportViewController: UIViewController {
    @IBOutlet private weak var periodControl: UISegmentedControl!
    @IBOutlet private weak var customRangeView: UIView!
    @IBOutlet private weak var fromPicker: UIDatePicker!
    @IBOutlet private weak var toPicker: UIDatePicker!
    @IBOutlet private weak var rangeRow: UIView!
    @IBOutlet private weak var rangeLabel: UILabel!
    @IBOutlet private weak var nextButton: UIButton!
    @IBOutlet private weak var profitLabel: UILabel!
    @IBOutlet private weak var soldLabel: UILabel!
    @IBOutlet private weak var replacedLabel: UILabel!
    @IBOutlet private weak var revenueLabel: UILabel!
    @IBOutlet private weak var chartTitleLabel: UILabel!
    @IBOutlet private weak var chartView: BarChartView!
    @IBOutlet private weak var emptyChartLabel: UILabel!
    @IBOutlet private var topRows: [UIView]!
    @IBOutlet private var topNameLabels: [UILabel]!
    @IBOutlet private var topValueLabels: [UILabel]!
    @IBOutlet private var topProgressViews: [UIProgressView]!
    @IBOutlet private weak var noTopStoresLabel: UILabel!

    private var period: ReportPeriod = .week
    private var anchorDate = Date()
    private let calendar = Calendar.reportCalendar

    override func viewDidLoad() {
        super.viewDidLoad()
        // Порядок outlet-коллекций не гарантирован, поэтому сортируем по tag (0, 1, 2) из Storyboard.
        topRows.sort { $0.tag < $1.tag }
        topNameLabels.sort { $0.tag < $1.tag }
        topValueLabels.sort { $0.tag < $1.tag }
        topProgressViews.sort { $0.tag < $1.tag }
        periodControl.selectedSegmentIndex = period.rawValue
        let today = Date()
        toPicker.date = today
        toPicker.maximumDate = today
        fromPicker.maximumDate = today
        fromPicker.date = calendar.date(byAdding: .day, value: -13, to: today) ?? today
        configureChart()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    // MARK: - Data

    private var currentInterval: DateInterval {
        if period == .custom {
            let start = calendar.startOfDay(for: min(fromPicker.date, toPicker.date))
            let lastDay = calendar.startOfDay(for: max(fromPicker.date, toPicker.date))
            let end = calendar.date(byAdding: .day, value: 1, to: lastDay) ?? lastDay
            return DateInterval(start: start, end: end)
        }
        return period.interval(containing: anchorDate, calendar: calendar) ?? DateInterval()
    }

    private func reload() {
        let interval = currentInterval
        let builder = ReportBuilder(settings: AppSettings.load(), calendar: calendar)
        let report = builder.build(from: AppEnvironment.storage().deliveries(), in: interval, period: period)

        customRangeView.isHidden = period != .custom
        rangeRow.isHidden = period == .custom
        rangeLabel.text = DateText.range(interval, period: period)
        nextButton.isEnabled = interval.end <= Date()

        profitLabel.text = report.profit.tenge
        soldLabel.text = report.sold.pieces
        replacedLabel.text = report.replaced.pieces
        revenueLabel.text = report.revenue.tenge
        chartTitleLabel.text = report.chartTitle

        updateChart(report)
        updateTopStores(report)
    }

    // MARK: - Chart (DGCharts)

    private func configureChart() {
        chartView.legend.enabled = false
        chartView.rightAxis.enabled = false
        chartView.leftAxis.axisMinimum = 0
        chartView.leftAxis.drawGridLinesEnabled = false
        chartView.leftAxis.drawAxisLineEnabled = false
        chartView.leftAxis.drawLabelsEnabled = false
        chartView.xAxis.labelPosition = .bottom
        chartView.xAxis.drawGridLinesEnabled = false
        chartView.xAxis.drawAxisLineEnabled = false
        chartView.xAxis.granularity = 1
        chartView.xAxis.labelTextColor = Theme.subText
        chartView.xAxis.labelFont = .systemFont(ofSize: 11, weight: .semibold)
        chartView.doubleTapToZoomEnabled = false
        chartView.pinchZoomEnabled = false
        chartView.scaleXEnabled = false
        chartView.scaleYEnabled = false
        chartView.highlightPerTapEnabled = false
        chartView.noDataText = ""
    }

    private func updateChart(_ report: Report) {
        emptyChartLabel.isHidden = !report.isEmpty
        let entries = report.bars.enumerated().map { index, bar in
            BarChartDataEntry(x: Double(index), y: Double(bar.value))
        }
        let maxValue = report.bars.map(\.value).max() ?? 0

        let dataSet = BarChartDataSet(entries: entries)
        dataSet.colors = report.bars.map { $0.value == maxValue && maxValue > 0 ? Theme.accent : Theme.chartSoft }
        dataSet.valueFont = .systemFont(ofSize: 11, weight: .bold)
        dataSet.valueTextColor = Theme.subText
        dataSet.valueFormatter = PiecesValueFormatter()
        dataSet.drawValuesEnabled = !report.isEmpty

        let data = BarChartData(dataSet: dataSet)
        data.barWidth = 0.6
        chartView.xAxis.valueFormatter = IndexAxisValueFormatter(values: report.bars.map(\.label))
        chartView.xAxis.labelCount = report.bars.count
        chartView.data = data
        chartView.animate(yAxisDuration: 0.4)
    }

    private func updateTopStores(_ report: Report) {
        let top = Array(report.topStores.prefix(topRows.count))
        let maxSold = top.first?.sold ?? 1
        noTopStoresLabel.isHidden = !top.isEmpty

        for (index, row) in topRows.enumerated() {
            guard index < top.count else {
                row.isHidden = true
                continue
            }
            row.isHidden = false
            topNameLabels[index].text = top[index].name
            topValueLabels[index].text = top[index].sold.pieces
            topProgressViews[index].progress = Float(top[index].sold) / Float(max(maxSold, 1))
        }
    }

    // MARK: - Actions

    @IBAction private func periodChanged(_ sender: UISegmentedControl) {
        period = ReportPeriod(rawValue: sender.selectedSegmentIndex) ?? .week
        anchorDate = Date()
        reload()
    }

    @IBAction private func previousTapped(_ sender: UIButton) {
        anchorDate = period.shift(anchorDate, by: -1, calendar: calendar)
        reload()
    }

    @IBAction private func nextTapped(_ sender: UIButton) {
        anchorDate = period.shift(anchorDate, by: 1, calendar: calendar)
        reload()
    }

    @IBAction private func customRangeChanged(_ sender: UIDatePicker) {
        reload()
    }
}

/// Подписи над столбцами: целое число штук, нули не показываем.
/// DefaultValueFormatter не подходит: DGCharts заменяет его своим и выводит «5,00».
final class PiecesValueFormatter: ValueFormatter {
    func stringForValue(_ value: Double, entry: ChartDataEntry, dataSetIndex: Int, viewPortHandler: ViewPortHandler?) -> String {
        value > 0 ? String(Int(value)) : ""
    }
}
