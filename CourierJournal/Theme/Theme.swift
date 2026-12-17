import UIKit

/// Цвета из дизайна в Figma. Сами значения лежат в Assets.xcassets,
/// поэтому их же можно выбирать в Storyboard.
enum Theme {
    static let background = UIColor(named: "Background") ?? .systemBackground
    static let ink = UIColor(named: "Ink") ?? .label
    static let subText = UIColor(named: "SubText") ?? .secondaryLabel
    static let accent = UIColor(named: "Accent") ?? .systemOrange
    static let accentSoft = UIColor(named: "AccentSoft") ?? .systemOrange
    static let accentText = UIColor(named: "AccentText") ?? .systemOrange
    static let blue = UIColor(named: "StoreBlue") ?? .systemBlue
    static let blueBg = UIColor(named: "StoreBlueBg") ?? .systemBlue
    static let sold = UIColor(named: "Sold") ?? .systemGreen
    static let repl = UIColor(named: "Repl") ?? .systemRed
    static let soldBg = UIColor(named: "SoldBg") ?? .systemGreen
    static let replBg = UIColor(named: "ReplBg") ?? .systemRed
    static let chartSoft = UIColor(named: "ChartSoft") ?? .systemOrange
    static let onDark = UIColor(named: "OnDark") ?? .lightGray
    static let line = UIColor(named: "Line") ?? .separator

    /// Внешний вид навигации и таб-бара для всего приложения.
    static func applyAppearance() {
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = background
        nav.shadowColor = .clear
        nav.titleTextAttributes = [.foregroundColor: ink, .font: UIFont.systemFont(ofSize: 17, weight: .bold)]
        nav.largeTitleTextAttributes = [.foregroundColor: ink, .font: UIFont.systemFont(ofSize: 32, weight: .heavy)]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = ink

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = ink
        tab.shadowColor = .clear
        let idle = UIColor(white: 0.71, alpha: 1)
        for layout in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            layout.normal.iconColor = idle
            layout.normal.titleTextAttributes = [.foregroundColor: idle]
            layout.selected.iconColor = accent
            layout.selected.titleTextAttributes = [.foregroundColor: accent]
        }
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab

        // Выбранный сегмент тёмный, поэтому текст на нём белый.
        let segmented = UISegmentedControl.appearance()
        segmented.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 13, weight: .bold)], for: .selected)
        segmented.setTitleTextAttributes([.foregroundColor: ink, .font: UIFont.systemFont(ofSize: 13, weight: .semibold)], for: .normal)
    }
}
